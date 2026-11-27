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
| **Compositor** | Umbriel *(migrating from KDE Plasma)* |
| **Shell** | Noctalia (Quickshell) |
| **Config formats** | TOML (Umbriel) · QML (Quickshell) |
| **Palettes** | Rosé Pine · Gruvbox · Tokyo Night · Ayu · Catppuccin Latte |

---

## 📁 Structure

```text
dotfiles/
├── kde-plasma/      # backup of my previous setup (not stowed automatically)
├── umbriel/         # ~/.config/umbriel/config.toml
├── noctalia/        # Noctalia settings
├── quickshell/      # my own QML experiments
├── shell/           # shell config, aliases
├── screenshots/
├── install.sh
└── .gitignore
```

Each folder mirrors `$HOME`, so `umbriel/.config/umbriel/config.toml` ends up at `~/.config/umbriel/config.toml`. The links are managed with [GNU Stow](https://www.gnu.org/software/stow/).

---

## 🚀 Install

> [!WARNING]
> Stow refuses to overwrite existing files. Back up your current configs first, and clone the repo into `~/dotfiles`.

```bash
sudo pacman -S stow git
git clone https://github.com/Caio-Gomes-CET26/dotfiles.git ~/dotfiles
cd ~/dotfiles

# everything at once
./install.sh

# or one package at a time
stow -t "$HOME" umbriel
```

To remove a package's links: `stow -D -t "$HOME" umbriel`.

---

## 🖼️ Wallpapers

Wallpapers live in a separate repository to keep this one light: **[wallpapers](https://github.com/Caio-Gomes-CET26/dotfiles/tree/main/wallpapers)**.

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
