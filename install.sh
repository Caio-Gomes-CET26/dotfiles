cat << 'EOF' > ~/Documents/dotfiles/install.sh
#!/usr/bin/env bash
set -e

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE}")" && pwd)"
BACKUP_DIR="$HOME/.dotfiles_backup_$(date +%Y%m%d_%H%M%S)"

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

install_noctalia() {
    echo "==> [Noctalia + Umbriel] Iniciando restauração..."
    mkdir -p "$HOME/.config"

    for dir in noctalia quickshell umbriel; do
        if [ -d "$DOTFILES_DIR/$dir" ]; then
            echo "==> Restaurando $dir..."
            [ -d "$HOME/.config/$dir" ] && cp -r "$HOME/.config/$dir" "$BACKUP_DIR/"
            mkdir -p "$HOME/.config/$dir"
            cp -rf "$DOTFILES_DIR/$dir/"* "$HOME/.config/$dir/"
        fi
    done

    # Garante que o layout customizado de teclado funcione no Wayland/Noctalia
    if [ -d "$DOTFILES_DIR/kde-plasma/xkb" ]; then
        mkdir -p "$HOME/.config/xkb/symbols"
        cp -f "$DOTFILES_DIR/kde-plasma/xkb/"* "$HOME/.config/xkb/symbols/"
    fi

    install_kitty
}

show_help() {
    echo "Uso: ./install.sh [OPÇÃO]"
    echo ""
    echo "Opções:"
    echo "  --noctalia   Instala Noctalia + Umbriel + Kitty + XKB (Wayland)"
    echo "  --kde        Instala KDE Plasma + XKB + Kitty"
    echo "  --all        Instala tudo (KDE + Noctalia + Umbriel + Kitty)"
    echo "  --help       Mostra esta ajuda"
}

# --- Execução Principal ---

case "$1" in
    --noctalia)
        backup_configs
        install_noctalia
        echo "==> Concluído (Noctalia + Umbriel + Kitty)!"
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
        echo "1) Noctalia + Umbriel + Kitty (--noctalia)"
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
EOF

chmod +x ~/Documents/dotfiles/install.sh

