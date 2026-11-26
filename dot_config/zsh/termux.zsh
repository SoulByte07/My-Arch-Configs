# ==========================================
# Termux-specific bootstrap (source this FIRST in .zshrc)
# ==========================================

# 1. Set ZDOTDIR so modular config works
export ZDOTDIR="${ZDOTDIR:-$HOME/.config/zsh}"

# 2. Ensure cache dirs exist (FIX for zcompile error)
mkdir -p "$HOME/.cache/zsh"
mkdir -p "$HOME/.cache/zsh/tools"
mkdir -p "$HOME/.cache/zsh/fzf-tab"
mkdir -p "$HOME/.cache/zsh/zcompcache"

# Override XDG_CACHE_HOME for zsh to use our writable dir
export XDG_CACHE_HOME="$HOME/.cache"

# 3. Install missing plugins locally if not present
# zsh-defer is already vendored in plugins/zsh-defer/ ✓

# fzf-tab (clone if missing)
if [[ ! -d "$HOME/.cache/zsh/fzf-tab" ]]; then
  git clone --depth 1 https://github.com/Aloxaf/fzf-tab "$HOME/.cache/zsh/fzf-tab"
fi

# zsh-autosuggestions (clone if missing)
if [[ ! -d "$HOME/.cache/zsh/zsh-autosuggestions" ]]; then
  git clone --depth 1 https://github.com/zsh-users/zsh-autosuggestions "$HOME/.cache/zsh/zsh-autosuggestions"
fi

# zsh-syntax-highlighting (clone if missing)
if [[ ! -d "$HOME/.cache/zsh/zsh-syntax-highlighting" ]]; then
  git clone --depth 1 https://github.com/zsh-users/zsh-syntax-highlighting "$HOME/.cache/zsh/zsh-syntax-highlighting"
fi

# 4. Powerlevel10k - install locally (not from system path)
if [[ ! -d "$HOME/.cache/zsh/powerlevel10k" ]]; then
  git clone --depth 1 https://github.com/romkatv/powerlevel10k.git "$HOME/.cache/zsh/powerlevel10k"
fi

# 5. Termux-specific aliases
alias pkgup='pkg update && pkg upgrade -y'
alias termux-reload='termux-reload-settings'
alias wake-lock='termux-wake-lock'
alias wake-unlock='termux-wake-unlock'

# 6. Android paths
export ANDROID_HOME="/data/data/com.termux/files"
export PATH="$ANDROID_HOME/usr/bin:$PATH"

# 7. Clipboard integration (requires termux-api)
if (( $+commands[termux-clipboard-get] )); then
  alias pbcopy='termux-clipboard-set'
  alias pbpaste='termux-clipboard-get'
fi