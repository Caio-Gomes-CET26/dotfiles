# Lista compartilhada pelo install.sh e pelo sync.sh.
# Formato: "caminho/no/repo:caminho/relativo/à/home"
#
# O install.sh copia estes arquivos do repo para o sistema.
# O sync.sh copia do sistema para o repo, criando o arquivo no repo se ele ainda
# não existir (é assim que um arquivo novo entra: basta uma linha aqui).
#
# As pastas noctalia/, quickshell/, umbriel/ e shell/kitty/ inteiras continuam
# sendo copiadas pelo install.sh; o sync.sh só atualiza nelas os arquivos que já
# estão no repo. Aqui ficam as pastas que vão para lugares diferentes (niri, fish,
# qt, session), o settings.toml do Noctalia (vive em ~/.local/state) e os arquivos
# novos que você quer que o sync encontre sozinho.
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

    # Noctalia: template da moldura da tela (o Noctalia gera o screen-frame.glsl a partir dele)
    "noctalia/templates/screen-frame.glsl.tpl:.config/noctalia/templates/screen-frame.glsl.tpl"

    # Umbriel: shaders da borda das janelas e da moldura da tela
    "umbriel/shaders/trans.glsl:.config/umbriel/shaders/trans.glsl"
    "umbriel/shaders/lesbian.glsl:.config/umbriel/shaders/lesbian.glsl"
    "umbriel/shaders/screen-frame.glsl:.config/umbriel/shaders/screen-frame.glsl"

    # Umbriel Cursor
    "umbriel/cursor.toml:.config/umbriel/cursor.toml"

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

# Arquivos que o Noctalia GERA a partir do wallpaper (mudam a cada troca de imagem).
# O sync.sh copia cada um só uma vez, quando ainda não existe no repo, e depois
# deixa em paz. Assim o "git diff" não enche de ruído. O repo guarda uma versão
# inicial, e o Noctalia regenera as cores certas quando aplica o tema.
GENERATED_FILES=(
    "umbriel/noctalia.toml"
    "umbriel/shaders/screen-frame.glsl"
)
