# MangoWM / Mangobar agent notes (~/.config/mango)

Not a code repo — live Hyprland/Wayland compositor config (MangoWM) + custom C bar (`mangobar`, `~/.local/bin/mangobar`). Treat edits as system config, not package code; source repo is at `/home/soul/01_Projects/08_Desktop/mangobar` (meson/nix also available; gcc line below is manual fallback).

## Structure (only non-obvious parts)

- `config.conf` -> sources `config/config.conf` (entry point, do not rename)
- `config/` — modular MangoWM files; `colors.conf` pulls Wallust tokens, `animation.conf` / `animations/` are swappable
- `mangobar/` — active theme via symlinks (`config.jsonc` -> `themes/<name>/config.jsonc`, `style.css` -> `themes/<name>/style.css`); `mangobar/.current_theme` records name; `MangobarStyles.sh` switches interactively (`SUPER+ALT+b`)
- `scripts/Refresh.sh` — unified refresh: kills rofi/dunst, restarts mangobar, syncs `rofi/.current_wallpaper` from `wallpaper_effects/.wallpaper_current`, sets `MANGO_INSTANCE_SIGNATURE`
- `wallust/` — generated palette (`colors-waybar.css`); `wallust.toml` + `wallust-hyprland.conf` configure extraction
- `wlogout/` — signals/logout menu themes; `rofi/` — rasi configs with wallpaper symlinks

## Commands that are easy to get wrong

- Reload everything (compositor + bar + dunst): `bash ~/.config/mango/scripts/Refresh.sh` or `SUPER+CTRL+r` (bind.conf line 38)
- Reload compositor config only: `mmsg dispatch reload_config` (needs `MANGO_INSTANCE_SIGNATURE`; bind `SUPER+r`)
- Restart mangobar only: `pkill -x mangobar; mangobar -c "$HOME/.config/mango/mangobar/config.jsonc" -s "$HOME/.config/mango/mangobar/style.css" &`
- Validate `config.jsonc` before restart: `python3 -c "import json; json.load(open('$HOME/.config/mango/mangobar/config.jsonc'))"`
- Rebuild binary: `cd /home/soul/01_Projects/08_Desktop/mangobar`; `gcc -O2 -DMANGOBAR_VERSION="0.2.2" -DSDBUS_LIBSYSTEMD -I. $(pkg-config --cflags libsystemd wayland-client wayland-cursor fcft pixman-1 cairo pango pangocairo libpulse libudev gdk-pixbuf-2.0) mangobar.c rtconfig.c style.c tray.c menu.c xdg-shell-protocol.c xdg-output-unstable-v1-protocol.c wlr-layer-shell-unstable-v1-protocol.c $(pkg-config --libs libsystemd wayland-client wayland-cursor fcft pixman-1 cairo pango pangocairo libpulse libudev gdk-pixbuf-2.0) -lrt -lcjson -lm -o mangobar`; install with `install -m 755 mangobar ~/.local/bin/mangobar` (never `cp`; avoids Text file busy when running)

## Critical constraints (would cause failure if missed)

- Mangobar is pure C/Cairo/Pixman layer-shell, not GTK. No pseudo-elements (`::before`), no flexbox, no unsupported CSS. `style.h` caps rules at `MANGOBAR_MAX_STYLE_RULES` (128); keep `style.css` concise.
- `mmsg` requires `MANGO_INSTANCE_SIGNATURE` in env (Refresh.sh finds it in `$XDG_RUNTIME_DIR`/`mango-*.sock`). Without it, reload commands silently fail.
- Binary precedence: `~/.local/bin/mangobar` is active; `/usr/bin/mangobar` is shadowed.
- Do not launch `mangobar` as a persistent foreground process in assistant/CLI contexts; always background or use Refresh.sh.
- `mangobar/.current_theme` and symlinks must stay consistent; manual theme edits should update both.
- Wallpaper/current links in `rofi/` are maintained by Refresh.sh; don't edit them by hand.

## References

- Source binary repo: `git@github.com:SoulByte07/mangobar.git` (`/home/soul/01_Projects/08_Desktop/mangobar`)
- Existing build flags / patch history are in that repo, not here.
