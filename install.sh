#!/usr/bin/env bash
set -e

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKUP_DIR="$HOME/.dotfiles_backup_$(date +%Y%m%d_%H%M%S)"

# Lista dos arquivos individuais (niri, fish, qt, session...) fica no files.sh,
# compartilhada com o sync.sh
source "$DOTFILES_DIR/files.sh"

# --- Funções auxiliares ---

# Guarda uma cópia de um arquivo do sistema dentro da pasta de backup
backup_file() {
    local dst="$1"
    local rel="${dst#"$HOME"/}"
    mkdir -p "$BACKUP_DIR/$(dirname "$rel")"
    cp -a "$dst" "$BACKUP_DIR/$rel"
}

# Troca o marcador @HOME@ pela sua home em todos os arquivos de texto de uma pasta
replace_home_marker() {
    local target="$1"
    if [ -e "$target" ]; then
        grep -rlI '@HOME@' "$target" 2>/dev/null | while IFS= read -r f; do
            sed -i "s|@HOME@|$HOME|g" "$f"
        done
    fi
    return 0
}

# Copia os arquivos da lista EXTRA_FILES (troca @HOME@ e faz backup se mudou)
install_mapped_files() {
    local tmp entry src dst
    tmp="$(mktemp)"
    chmod 644 "$tmp"

    for entry in "${EXTRA_FILES[@]}"; do
        src="$DOTFILES_DIR/${entry%%:*}"
        dst="$HOME/${entry#*:}"

        if [ ! -e "$src" ]; then
            continue
        fi

        sed "s|@HOME@|$HOME|g" "$src" > "$tmp"
        mkdir -p "$(dirname "$dst")"

        if [ -e "$dst" ] && ! cmp -s "$tmp" "$dst"; then
            backup_file "$dst"
        fi

        cp "$tmp" "$dst"
        if [ -x "$src" ]; then
            chmod +x "$dst"
        fi
    done

    rm -f "$tmp"
}

# --- Funções Modulares ---

backup_configs() {
    mkdir -p "$BACKUP_DIR"
    echo "==> Criando backup de segurança em: $BACKUP_DIR"
}

install_kitty() {
    if [ -d "$DOTFILES_DIR/shell/kitty" ]; then
        echo "==> [Kitty] Restaurando configurações e imagens..."
        [ -d "$HOME/.config/kitty" ] && cp -r "$HOME/.config/kitty" "$BACKUP_DIR/"
        mkdir -p "$HOME/.config/kitty"
        cp -rf "$DOTFILES_DIR/shell/kitty/"* "$HOME/.config/kitty/"
    fi
}

install_xkb() {
    if [ -d "$DOTFILES_DIR/kde-plasma/xkb" ]; then
        echo "==> [Teclado] Restaurando layout customizado (XKB)..."
        # Wayland / Noctalia (pasta do utilizador, sem sudo)
        mkdir -p "$HOME/.config/xkb/symbols"
        cp -f "$DOTFILES_DIR/kde-plasma/xkb/"* "$HOME/.config/xkb/symbols/"

        # X11 / Sistema (para o KDE Plasma)
        echo "==> [Teclado] Aplicando layout no sistema (pode pedir senha sudo)..."
        sudo cp -f "$DOTFILES_DIR/kde-plasma/xkb/"* /usr/share/X11/xkb/symbols/
    fi
}

install_kde() {
    echo "==> [KDE Plasma] Iniciando restauração..."
    for file in kdeglobals kglobalshortcutsrc plasmashellrc plasma-org.kde.plasma.desktop-appletsrc kcminputrc kxkbrc kwinrc; do
        [ -f "$HOME/.config/$file" ] && cp "$HOME/.config/$file" "$BACKUP_DIR/"
    done

    mkdir -p "$HOME/.config"
    cp -f "$DOTFILES_DIR/kde-plasma/"*rc "$HOME/.config/" 2>/dev/null || true

    if [ -d "$DOTFILES_DIR/kde-plasma/share/desktoptheme" ]; then
        mkdir -p "$HOME/.local/share/plasma"
        cp -rf "$DOTFILES_DIR/kde-plasma/share/desktoptheme" "$HOME/.local/share/plasma/"
    fi

    if [ -d "$DOTFILES_DIR/kde-plasma/share/color-schemes" ]; then
        mkdir -p "$HOME/.local/share"
        cp -rf "$DOTFILES_DIR/kde-plasma/share/color-schemes" "$HOME/.local/share/"
    fi

    install_xkb
    install_kitty

    if pgrep -x "plasmashell" > /dev/null; then
        echo "==> [KDE Plasma] Reiniciando Plasma Shell..."
        kquitapp6 plasmashell || killall plasmashell
        nohup kstart plasmashell >/dev/null 2>&1 &
    fi
}

# niri + fish + Qt + sessão (portais e variáveis de ambiente) + tema GTK
install_desktop_extras() {
    echo "==> [niri/fish/Qt/sessão] Instalando arquivos individuais..."
    install_mapped_files

    # A config do niri inclui arquivos gerados pelo Noctalia; numa instalação
    # nova eles ainda não existem e o niri recusaria a config.
    # Cria vazios até o Noctalia gerar os de verdade.
    if [ -d "$DOTFILES_DIR/niri" ]; then
        mkdir -p "$HOME/.config/niri"
        for f in noctalia.kdl noctalia-extra.kdl; do
            if [ ! -e "$HOME/.config/niri/$f" ]; then
                touch "$HOME/.config/niri/$f"
            fi
        done
    fi

    # GTK: liga o tema escuro (adw-gtk3) e o cursor, se estiverem instalados
    if command -v gsettings >/dev/null; then
        for d in /usr/share/themes "$HOME/.local/share/themes"; do
            if [ -d "$d/adw-gtk3-dark" ]; then
                gsettings set org.gnome.desktop.interface gtk-theme adw-gtk3-dark || true
                break
            fi
        done
        gsettings set org.gnome.desktop.interface color-scheme prefer-dark || true
        for d in /usr/share/icons "$HOME/.local/share/icons"; do
            if [ -d "$d/Bibata-Modern-Ice" ]; then
                gsettings set org.gnome.desktop.interface cursor-theme Bibata-Modern-Ice || true
                break
            fi
        done
    fi

    # Pede para o Noctalia recarregar e regenerar os templates a partir do wallpaper
    if command -v noctalia >/dev/null && noctalia msg config-reload >/dev/null 2>&1; then
        noctalia msg templates-apply >/dev/null 2>&1 || true
    fi

    # Validação (só avisa, não interrompe a instalação)
    if command -v niri >/dev/null; then
        niri validate || echo "==> Aviso: o niri reclamou da config (veja a mensagem acima)."
    fi
    if command -v umbriel >/dev/null; then
        umbriel config validate || echo "==> Aviso: o Umbriel reclamou da config (veja a mensagem acima)."
    fi
}

install_noctalia() {
    echo "==> [Noctalia + Umbriel] Iniciando restauração..."
    mkdir -p "$HOME/.config"

    for dir in noctalia quickshell umbriel; do
        if [ -d "$DOTFILES_DIR/$dir" ]; then
            echo "==> Restaurando $dir..."
            [ -d "$HOME/.config/$dir" ] && cp -r "$HOME/.config/$dir" "$BACKUP_DIR/"
            mkdir -p "$HOME/.config/$dir"
            cp -rf "$DOTFILES_DIR/$dir/"* "$HOME/.config/$dir/"
            # Arquivos copiados do outro repo podem ter o marcador @HOME@
            replace_home_marker "$HOME/.config/$dir"
        fi
    done

    # O settings.toml do Noctalia vive em ~/.local/state (tratado em install_mapped_files),
    # então tira a cópia que foi parar em ~/.config/noctalia
    if [ -f "$DOTFILES_DIR/noctalia/settings.toml" ]; then
        rm -f "$HOME/.config/noctalia/settings.toml"
    fi

    # Garante que o layout customizado de teclado funcione no Wayland/Noctalia
    if [ -d "$DOTFILES_DIR/kde-plasma/xkb" ]; then
        mkdir -p "$HOME/.config/xkb/symbols"
        cp -f "$DOTFILES_DIR/kde-plasma/xkb/"* "$HOME/.config/xkb/symbols/"
    fi

    install_kitty
    install_desktop_extras
}

show_help() {
    echo "Uso: ./install.sh [OPÇÃO]"
    echo ""
    echo "Opções:"
    echo "  --noctalia   Instala Noctalia + Umbriel + niri + fish + Qt + sessão + Kitty + XKB (Wayland)"
    echo "  --kde        Instala KDE Plasma + XKB + Kitty"
    echo "  --all        Instala tudo (KDE + Noctalia + Umbriel + niri + Kitty)"
    echo "  --help       Mostra esta ajuda"
}

# --- Execução Principal ---

case "$1" in
    --noctalia)
        backup_configs
        install_noctalia
        echo "==> Concluído (Noctalia + Umbriel + niri + Kitty)!"
        ;;
    --kde)
        backup_configs
        install_kde
        echo "==> Concluído (KDE Plasma + XKB + Kitty)!"
        ;;
    --all)
        backup_configs
        install_kde
        install_noctalia
        echo "==> Tudo restaurado com sucesso!"
        ;;
    --help|-h)
        show_help
        ;;
    *)
        echo "Qual ambiente você deseja restaurar?"
        echo "1) Noctalia + Umbriel + niri + Kitty (--noctalia)"
        echo "2) KDE Plasma + XKB + Kitty (--kde)"
        echo "3) Tudo (--all)"
        read -rp "Escolha [1-3]: " opt
        case "$opt" in
            1) "$0" --noctalia ;;
            2) "$0" --kde ;;
            3) "$0" --all ;;
            *) echo "Opção inválida."; exit 1 ;;
        esac
        ;;
esac
