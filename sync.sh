#!/usr/bin/env bash
# Copia as configs atuais do sistema para dentro do repo (o contrário do install.sh).
# A sua home vira o marcador @HOME@, então o repo não guarda o seu nome de usuário.
#
# Nas pastas inteiras (noctalia, umbriel, quickshell, shell/kitty) ele só atualiza
# arquivos que JÁ existem no repo. Isso evita trazer cache e arquivos gerados.
# Arquivo novo: acrescente uma linha no files.sh (ou copie na mão uma vez).
# O sync avisa no final quando acha arquivos novos no sistema.
#
# Uso: ./sync.sh [--noctalia | --kde | --all]
# Depois: git status, git diff, git add -A, git commit
set -e

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$DOTFILES_DIR/files.sh"

# --- Funções auxiliares ---

# Diz se um caminho do repo (ex.: noctalia/settings.toml) está na lista EXTRA_FILES
is_extra() {
    local rel="$1" e
    for e in "${EXTRA_FILES[@]}"; do
        if [ "${e%%:*}" = "$rel" ]; then
            return 0
        fi
    done
    return 1
}

# Diz se um caminho do repo está na lista GENERATED_FILES (gerado pelo Noctalia)
is_generated() {
    local rel="$1" g
    for g in "${GENERATED_FILES[@]}"; do
        if [ "$g" = "$rel" ]; then
            return 0
        fi
    done
    return 1
}

# Copia um arquivo do sistema para o repo. Em arquivos de texto, troca a home por @HOME@
copy_to_repo() {
    local src="$1" dst="$2"
    mkdir -p "$(dirname "$dst")"
    cp "$src" "$dst"
    if grep -qI . "$dst"; then
        sed -i "s|$HOME|@HOME@|g" "$dst"
    fi
}

# Limpa o settings.toml antes de ele ir para o repo:
#  - tira os blocos do wallpaper atual (mudam a cada 15 minutos e só gerariam ruído);
#  - tira chaves de API e senhas que plugins guardam em texto puro (o repo é público).
strip_settings_noise() {
    local file="$1"
    awk '
        /^[[:space:]]*\[/ { skip = ($0 ~ /^[[:space:]]*\[wallpaper\.(default|last|monitors\.)/) }
        !skip { print }
    ' "$file" > "$file.tmp"
    mv "$file.tmp" "$file"
    sed -i -E '/^[[:space:]]*(api_key|apikey|token|access_token|refresh_token|secret|client_secret)[[:space:]]*=/d' "$file"
}

# Atualiza, dentro de uma pasta do repo, cada arquivo que existe também no sistema
sync_dir() {
    local repo_dir="$1" sys_dir="$2" f rel
    if [ ! -d "$DOTFILES_DIR/$repo_dir" ]; then
        return 0
    fi
    while IFS= read -r f; do
        rel="${f#"$DOTFILES_DIR/$repo_dir/"}"
        if is_extra "$repo_dir/$rel"; then
            continue
        fi
        if is_generated "$repo_dir/$rel"; then
            continue
        fi
        if [ -f "$sys_dir/$rel" ]; then
            copy_to_repo "$sys_dir/$rel" "$f"
        else
            echo "aviso: $sys_dir/$rel não existe no sistema (o repo continua com a cópia antiga)" >&2
        fi
    done < <(find "$DOTFILES_DIR/$repo_dir" -type f)
}

# Arquivos individuais da lista EXTRA_FILES (niri, fish, qt, session, shaders, settings.toml)
sync_extra() {
    local entry src dst rel
    for entry in "${EXTRA_FILES[@]}"; do
        rel="${entry%%:*}"
        src="$HOME/${entry#*:}"
        dst="$DOTFILES_DIR/$rel"
        if is_generated "$rel" && [ -e "$dst" ]; then
            continue
        fi
        if [ -f "$src" ]; then
            copy_to_repo "$src" "$dst"
            if [ "$rel" = "noctalia/settings.toml" ]; then
                strip_settings_noise "$dst"
            fi
        else
            echo "aviso: $src não existe, pulando" >&2
        fi
    done
}

# Avisa de arquivos que existem no sistema e ainda não estão no repo
warn_new_files() {
    local pair repo_dir sys_dir f rel found=false
    for pair in "umbriel:$HOME/.config/umbriel" "noctalia:$HOME/.config/noctalia"; do
        repo_dir="${pair%%:*}"
        sys_dir="${pair#*:}"
        if [ ! -d "$sys_dir" ]; then
            continue
        fi
        while IFS= read -r f; do
            rel="${f#"$sys_dir"/}"
            if [ ! -e "$DOTFILES_DIR/$repo_dir/$rel" ]; then
                if [ "$found" = false ]; then
                    echo ""
                    echo "==> Arquivos novos no sistema que o repo ainda não tem."
                    echo "    Para versionar, acrescente uma linha no files.sh e rode o sync de novo:"
                    found=true
                fi
                echo "    $f"
            fi
        done < <(find "$sys_dir" -type f ! -name '*.bak*' ! -name 'colors-final' ! -name '.setup-complete')
    done
}

# --- Funções Modulares (espelham as do install.sh) ---

sync_kitty() {
    echo "==> [Kitty] Atualizando..."
    sync_dir shell/kitty "$HOME/.config/kitty"
}

sync_xkb() {
    echo "==> [Teclado] Atualizando layout customizado (XKB)..."
    sync_dir kde-plasma/xkb "$HOME/.config/xkb/symbols"
}

sync_kde() {
    echo "==> [KDE Plasma] Atualizando..."
    local f name
    for f in "$DOTFILES_DIR"/kde-plasma/*rc; do
        if [ ! -f "$f" ]; then
            continue
        fi
        name="$(basename "$f")"
        if [ -f "$HOME/.config/$name" ]; then
            copy_to_repo "$HOME/.config/$name" "$f"
        else
            echo "aviso: $HOME/.config/$name não existe, pulando" >&2
        fi
    done
    sync_dir kde-plasma/share/desktoptheme "$HOME/.local/share/plasma/desktoptheme"
    sync_dir kde-plasma/share/color-schemes "$HOME/.local/share/color-schemes"
    sync_xkb
    sync_kitty
}

sync_noctalia() {
    echo "==> [Noctalia + Umbriel + niri] Atualizando..."
    sync_dir noctalia "$HOME/.config/noctalia"
    sync_dir quickshell "$HOME/.config/quickshell"
    sync_dir umbriel "$HOME/.config/umbriel"
    sync_extra
    sync_xkb
    sync_kitty
    warn_new_files
}

# Antes de mandar para o GitHub: procura palavras que costumam indicar segredos
check_secrets() {
    local hits
    hits="$(grep -rInEi '(token|secret|api[_-]?key|passw(or)?d)' "$DOTFILES_DIR" \
        --exclude-dir=.git --exclude-dir=screenshots \
        --exclude=sync.sh --exclude=install.sh --exclude=files.sh --exclude=README.md \
        2>/dev/null | head -n 20 || true)"
    if [ -n "$hits" ]; then
        echo ""
        echo "==> ATENÇÃO: estas linhas parecem ter segredos. Confira antes de dar push:"
        echo "$hits"
    fi
}

show_help() {
    echo "Uso: ./sync.sh [OPÇÃO]"
    echo ""
    echo "Copia as configs do usuário atual para dentro do repo."
    echo ""
    echo "Opções:"
    echo "  --noctalia   Noctalia + Umbriel + quickshell + niri + fish + Qt + sessão + Kitty + XKB"
    echo "  --kde        KDE Plasma + XKB + Kitty"
    echo "  --all        Tudo"
    echo "  --help       Mostra esta ajuda"
    echo ""
    echo "Rode só no usuário cujas configs você quer guardar no repo."
}

# --- Execução Principal ---

case "${1:-}" in
    --noctalia)
        sync_noctalia
        ;;
    --kde)
        sync_kde
        ;;
    --all)
        sync_kde
        sync_noctalia
        ;;
    *)
        show_help
        exit 0
        ;;
esac

check_secrets
echo ""
echo "==> ok — rode 'git status' e 'git diff' para ver o que mudou"
