# Distrobox Arch Linux Zsh Setup Guide

This guide details how to set up your modular, performance-optimized Zsh configuration within an Arch Linux Distrobox container.

## 1. Create and Enter the Distrobox
If you haven't created the container yet, initialize it using the official Arch Linux image:

```bash
distrobox create -n arch-dev -i archlinux:latest
distrobox enter arch-dev
```

## 2. Install Core Dependencies
Once inside the Arch container, update the system and install the required CLI tools and Zsh plugins.

```bash
# Update system
sudo pacman -Syu

# Install core tools
sudo pacman -S --needed \
    zsh \
    fzf \
    zoxide \
    thefuck \
    neovim \
    yazi \
    eza \
    bat \
    git-delta \
    fd \
    ripgrep \
    lazygit \
    trash-cli \
    wl-clipboard \
    zathura

# Install Zsh plugins available in official repos
sudo pacman -S --needed \
    zsh-autosuggestions \
    zsh-syntax-highlighting
```

## 3. Install AUR Dependencies (fzf-tab)
Your configuration specifically looks for `fzf-tab-git`. Install an AUR helper like `yay` to manage this.

```bash
# Install yay
sudo pacman -S --needed base-devel git
git clone https://aur.archlinux.org/yay-bin.git
cd yay-bin && makepkg -si && cd .. && rm -rf yay-bin

# Install fzf-tab, p10k, and rmtrash
yay -S fzf-tab-git zsh-theme-powerlevel10k rmtrash
```

## 4. Configure Shell Entry
To ensure the container starts with Zsh and uses your custom configuration:

### Option A: Set Zsh as default in the container
```bash
sudo chsh -s /usr/bin/zsh $USER
```

### Option B: Manual trigger (for testing)
```bash
ZDOTDIR=~/.config/zsh zsh
```

## 5. Initialization & Caching
The first time you start Zsh in the container, it will automatically:
- **Generate Caches**: Creates `~/.cache/zsh/tools/fzf.zsh` and `zoxide.zsh`.
- **Compile Bytecode**: Runs `zcompile` on your config files asynchronously via `zsh-defer`.
- **Instant Prompt**: Powerlevel10k will generate its instant prompt cache.

## Troubleshooting & Tips
- **Nerd Fonts**: Ensure your **host terminal** is using a [Nerd Font](https://www.nerdfonts.com/) for icons.
- **ZDOTDIR**: Ensure your host's `$HOME` has a `.zshenv` or that `ZDOTDIR` is correctly exported to point to `~/.config/zsh`.
- **Update Cache**: If you change tools or paths, use the provided alias: `zsh-update-cache`.
sh-update-cache`.
