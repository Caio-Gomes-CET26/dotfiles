# Lista compartilhada pelo install.sh e pelo sync.sh.
# Formato: "caminho/no/repo:caminho/relativo/à/home"
#
# As pastas noctalia/, quickshell/, umbriel/ e shell/kitty/ inteiras NÃO ficam aqui:
# o install.sh e o sync.sh já cuidam delas. Aqui ficam só as pastas que vão para
# lugares diferentes (niri, fish, qt, session) e o settings.toml do Noctalia,
# que vive em ~/.local/state e não em ~/.config.
EXTRA_FILES=(
    # niri (compositor alternativo)
    "niri/config.kdl:.config/niri/config.kdl"
    "niri/cfg/animation.kdl:.config/niri/cfg/animation.kdl"
    "niri/cfg/autostart.kdl:.config/niri/cfg/autostart.kdl"
    "niri/cfg/display.kdl:.config/niri/cfg/display.kdl"
    "niri/cfg/input.kdl:.config/niri/cfg/input.kdl"
    "niri/cfg/keybinds.kdl:.config/niri/cfg/keybinds.kdl"
    "niri/cfg/layout.kdl:.config/niri/cfg/layout.kdl"
    "niri/cfg/misc.kdl:.config/niri/cfg/misc.kdl"
    "niri/cfg/rules.kdl:.config/niri/cfg/rules.kdl"

    # Noctalia: estado da interface (fica fora do ~/.config)
    "noctalia/settings.toml:.local/state/noctalia/settings.toml"

    # fish
    "fish/conf.d/noctalia-fzf.fish:.config/fish/conf.d/noctalia-fzf.fish"

    # Qt (tema via qt5ct/qt6ct com as cores do Noctalia)
    "qt/qt6ct.conf:.config/qt6ct/qt6ct.conf"
    "qt/qt5ct.conf:.config/qt5ct/qt5ct.conf"

    # Sessão: variáveis de ambiente e portais
    "session/environment.d/10-desktop.conf:.config/environment.d/10-desktop.conf"
    "session/xdg-desktop-portal/niri-portals.conf:.config/xdg-desktop-portal/niri-portals.conf"
    "session/xdg-desktop-portal/portals.conf:.config/xdg-desktop-portal/portals.conf"
)
