# dotfiles
<!-- Palette: Rosé Pine (dark) / Rosé Pine Dawn (light) -->

<div align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="https://capsule-render.vercel.app/api?type=waving&color=26233a&height=120&section=header&text=DOTFILES&fontSize=48&fontAlignY=45&fontColor=ebbcba&animation=fadeIn" />
    <source media="(prefers-color-scheme: light)" srcset="https://capsule-render.vercel.app/api?type=waving&color=f2e9e1&height=120&section=header&text=DOTFILES&fontSize=48&fontAlignY=45&fontColor=575279&animation=fadeIn" />
    <img src="https://capsule-render.vercel.app/api?type=waving&color=26233a&height=120&section=header&text=DOTFILES&fontSize=48&fontAlignY=45&fontColor=ebbcba&animation=fadeIn" width="100%" alt="Dotfiles" />
  </picture>

  <b>☯ My Linux setup, from Plasma to Umbriel</b>
  <br><br>

  <img src="https://img.shields.io/badge/CachyOS-f6c177?style=for-the-badge&logo=cachyos&logoColor=191724" alt="CachyOS"/><img src="https://img.shields.io/badge/KDE_Plasma-31748f?style=for-the-badge&logo=kde&logoColor=e0def4" alt="KDE Plasma"/><img src="https://img.shields.io/badge/Umbriel-eb6f92?style=for-the-badge&logoColor=191724" alt="Umbriel"/><img src="https://img.shields.io/badge/Noctalia-c4a7e7?style=for-the-badge&logoColor=191724" alt="Noctalia"/><img src="https://img.shields.io/badge/Quickshell-908caa?style=for-the-badge&logoColor=191724" alt="Quickshell"/>
</div>

---

## 📸 Screenshots

<!-- Add your screenshots to /screenshots and uncomment:
<div align="center">
  <img src="screenshots/desktop.png" width="49%" alt="Desktop"/>
  <img src="screenshots/launcher.png" width="49%" alt="Launcher"/>
</div>
-->

*Coming soon.*

---

## 🖥️ Setup

| | |
|---|---|
| **OS** | CachyOS |
| **Compositor** | Umbriel *(niri as an alternative; migrating from KDE Plasma)* |
| **Shell** | Noctalia (Quickshell) |
| **Config formats** | TOML (Umbriel, Noctalia) · KDL (niri) · QML (Quickshell) |
| **Palettes** | Rosé Pine · Gruvbox · Tokyo Night · Ayu · Catppuccin Latte |

---

## 📁 Structure

```text
dotfiles/
├── fish/            # fish config
├── kde-plasma/      # backup of my previous setup (only used with --kde / --all)
├── niri/            # niri config (alternative compositor)
├── noctalia/        # Noctalia config, templates and settings
├── qt/              # qt5ct / qt6ct theme
├── quickshell/      # my own QML experiments
├── screenshots/
├── session/         # environment variables and xdg-desktop-portal config
├── shell/           # shell config, aliases, Kitty
├── umbriel/         # Umbriel config and keybinds
├── files.sh         # list of individual files (used by install.sh and sync.sh)
├── install.sh       # repo -> system
├── sync.sh          # system -> repo
└── .gitignore
```

Files are **copied**, not symlinked. Whole folders (`noctalia`, `quickshell`, `umbriel`, `shell/kitty`) go to `~/.config/<name>`, and the individual files listed in `files.sh` (niri, fish, qt, session, Noctalia's `settings.toml`) go to their own places.

Paths that contain a home directory are stored as `@HOME@` in the repo. `install.sh` replaces it with your real home, and `sync.sh` does the reverse.

---

## 🚀 Install

> [!NOTE]
> The script only copies configs. Install Umbriel, Noctalia, niri and the other programs first.

> [!WARNING]
> Existing configs are overwritten. A backup of whatever was there is saved to `~/.dotfiles_backup_<date>`.

```bash
sudo pacman -S git
git clone https://github.com/Caio-Gomes-CET26/dotfiles.git ~/dotfiles
cd ~/dotfiles

./install.sh --noctalia   # Noctalia + Umbriel + niri + fish + Qt + session + Kitty + XKB
./install.sh --kde        # KDE Plasma + XKB + Kitty
./install.sh --all        # everything
./install.sh              # no option: asks which one
```

---

## 🔄 Keeping the repo updated

After changing something on your machine, copy the configs back into the repo:

```bash
./sync.sh --noctalia      # or --kde / --all
git diff                  # review before committing
git add -A && git commit -m "Update configs"
```

`sync.sh` only updates files that already exist in the repo, so caches and generated files stay out. Add a new config file to the repo by hand once, and the sync takes over from there.

---

## 🖼️ Wallpapers

Wallpapers live in a separate repository to keep this one light: **[wallpapers](https://github.com/Caio-Gomes-CET26/wallpapers)**.

---

## 🙏 Credits

The niri, fish, Qt, session and part of the Noctalia/Umbriel setup are based on the dotfiles of **[AUTHOR NAME](LINK TO THE ORIGINAL REPO)**. Thanks!

---

## ⚠️ Notes

- Made for **my** machine. Read before copying, and take what's useful.
- Paths and options may change as I learn Umbriel and Noctalia.

<div align="center">

*☯ Between light and dark, the code runs.*

</div>

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="https://capsule-render.vercel.app/api?type=waving&color=26233a&height=70&section=footer" />
  <source media="(prefers-color-scheme: light)" srcset="https://capsule-render.vercel.app/api?type=waving&color=f2e9e1&height=70&section=footer" />
  <img src="https://capsule-render.vercel.app/api?type=waving&color=26233a&height=70&section=footer" width="100%" alt="" />
</picture>
