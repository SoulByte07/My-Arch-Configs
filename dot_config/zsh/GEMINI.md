# Zsh Configuration (Dotfiles)

This directory contains a modular and performance-optimized Zsh configuration. It focuses on fast startup times, interactive features (via `fzf` and `fzf-tab`), and a polished visual experience using the Powerlevel10k theme.

## Project Overview

- **Modular Architecture**: Configuration is split into logical files (`options.zsh`, `aliases.zsh`, `functions.zsh`, `plugins.zsh`).
- **Performance Optimized**:
  - Uses [zsh-defer](https://github.com/romkatv/zsh-defer) for non-blocking plugin and initialization loading.
  - Caches heavy initializations (`fzf`, `zoxide`) in `~/.cache/zsh/tools`.
  - RAM-based completion cache (`.zcompdump` stored in `/tmp` or `$XDG_RUNTIME_DIR`).
  - Asynchronous background compilation of configuration files to `.zwc` bytecode.
- **Theme**: [Powerlevel10k](https://github.com/romkatv/powerlevel10k) with Catppuccin Mocha color scheme.
- **Key Plugins**: `fzf-tab`, `zsh-autosuggestions`, `zsh-syntax-highlighting`.

## Directory Structure

- `.zshrc`: Main entry point. Sources components and manages initialization order.
- `.zshenv`: Environment variables (loaded before `.zshrc`).
- `options.zsh`: Shell options, history settings, and complex `fzf-tab` preview configurations.
- `aliases.zsh`: Command aliases (includes modern tool replacements like `eza` for `ls`).
- `functions.zsh`: Entry point for custom functions; manages the `autoload` of the `functions/` directory.
- `plugins.zsh`: Plugin loading logic, primarily using `zsh-defer`.
- `p10k.zsh`: Powerlevel10k theme configuration.
- `functions/`: Individual files for autoloaded functions (mostly interactive `fzf` wrappers).
- `plugins/`: Local plugin storage (e.g., `zsh-defer`).

## Key Commands & Aliases

### Modern Tools
- `v`: `nvim`
- `f`: `yazi` (Terminal file manager)
- `l`, `ll`, `la`: `eza` (Modern `ls`)
- `lg`: `lazygit`
- `zsh-update-cache`: Clears cached tool initializations and reloads shell.

### Custom Functions (`functions/`)
- `fkill`: Interactive process killer via `fzf`.
- `lfcd`: File manager (`yazi`/`lf`) integration to change directory on exit.
- `op`: Interactive file opener via `fzf`.
- `gc`: Git commit helper.
- `vm`: Virtual machine management helper.
- `s`: SSH helper with `fzf`.

## Development Conventions

- **Modularity**: Add new aliases to `aliases.zsh`, options to `options.zsh`, and standalone functions as separate files in the `functions/` directory.
- **Lazy Loading**: Prefer `zsh-defer` or `autoload` for anything that doesn't need to be immediate to keep startup times under 50ms.
- **Caching**: If adding a heavy tool initialization (e.g., `eval "$(tool init zsh)"`), follow the caching pattern used for `fzf` and `zoxide` in `.zshrc`.
- **Previews**: `fzf-tab` previews are configured in `options.zsh`. Use `bat` for file previews and `delta` for git previews.

## Usage

To reload the configuration:
```zsh
source ~/.config/zsh/.zshrc
# or use the alias
zsh-update-cache
```

The configuration expects several modern CLI tools to be installed: `fzf`, `zoxide`, `eza`, `bat`, `delta`, `yazi`, `fd`, `ripgrep`, and `thefuck`.
