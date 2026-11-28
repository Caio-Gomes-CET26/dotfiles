#!/usr/bin/env bash
# Copia as configs atuais do sistema para dentro do repo (o contrário do install.sh).
# A sua home vira o marcador @HOME@, então o repo não guarda o seu nome de usuário.
#
# Só atualiza arquivos que JÁ existem no repo. Isso evita trazer cache e arquivos
# gerados. Se criar um arquivo novo de config, copie ele na mão para o repo uma vez;
# nas próximas vezes o sync cuida dele.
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

# Copia um arquivo do sistema para o repo. Em arquivos de texto, troca a home por @HOME@
copy_to_repo() {
    local src="$1" dst="$2"
    mkdir -p "$(dirname "$dst")"
    cp "$src" "$dst"
    if grep -qI . "$dst"; then
        sed -i "s|$HOME|@HOME@|g" "$dst"
    fi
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
        if [ -f "$sys_dir/$rel" ]; then
            copy_to_repo "$sys_dir/$rel" "$f"
        else
            echo "aviso: $sys_dir/$rel não existe no sistema (o repo continua com a cópia antiga)" >&2
        fi
    done < <(find "$DOTFILES_DIR/$repo_dir" -type f)
}

# Arquivos individuais da lista EXTRA_FILES (niri, fish, qt, session, settings.toml)
sync_extra() {
    local entry src dst
    for entry in "${EXTRA_FILES[@]}"; do
        src="$HOME/${entry#*:}"
        dst="$DOTFILES_DIR/${entry%%:*}"
        if [ -f "$src" ]; then
            copy_to_repo "$src" "$dst"
        else
            echo "aviso: $src não existe, pulando" >&2
        fi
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
