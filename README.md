## Install (Arch-based only)

```bash
git clone <repo-url> ~/dots
cd ~/dots
./install.sh
```

Installs Arch packages via `pacman`, builds [`ble.sh`](https://github.com/akinomyoga/ble.sh) and [`fetchit`](https://codeberg.org/nzuum/fetchit), symlinks configs (backing up any existing ones to `~/.dotfiles-backup-*`), and enables `keyd`.

Flags:
- `--nvim-base` — link `nvim-base/` instead of full `nvim/`
- `--no-packages` — skip package and source installs (symlinks only)
- `--no-keyd` — skip `/etc/keyd/default.conf` and `keyd.service`
- `--no-vscode` — skip `VSCode/settings.json`

After installing the full Neovim config, open `nvim` (0.12+) to let `vim.pack` install plugins, then install the LSP/formatter/DAP tools:

```vim
:MasonInstall ruff basedpyright json-lsp marksman vtsls clangd cpptools prettier
```

---

## Desktop

- **Window manager**: `i3` (+ `xfce4`) 
- **Compositor**: `picom` 
- **Launcher**: `rofi` - Input that doesn't match an app is handled automatically:
  - **URLs / domains** → open in Firefox
  - **Math / `=expr`** → evaluate with `qalc` (`=` forces unit/conversion eval); Enter copies result
  - **`!t text` / `!t:<lang> text`** → translate via `translate-shell` (`trans`), falls back to Google Translate in Firefox
  - **Anything else** → run as a shell command
- **Wallpaper**: `nitrogen`
- **Screenshots**: `flameshot`

## Keyboard (`keyd`)

System-wide remap in `keyd/default.conf` (`/etc/keyd/default.conf`):
- **Hold `CapsLock`** → `nav` layer: `hjkl` arrows, `asdf` = `Alt` / `Meta` / `Shift` / `Ctrl`, `i` = `Backspace`, `p` = `Enter`
- **`Space`** → tap for Space, hold (>200ms) for `Meta` (`Super`)

## Terminal & Shell

- **Emulator**: `kitty`
- **Bash** 
  - Vi mode + [`ble.sh`](https://github.com/akinomyoga/ble.sh), directory + git branch prompt, `bat` as `MANPAGER`.
  - Custom `Ctrl-r` deduplicated `fzf` history search (bound in vi insert/normal and emacs modes).
 - **Tmux** 

## Neovim

- `nvim/` — full config:

- `nvim-base/` — generic base without LSP, formatters, or DAP.


## Other Tools

- **fetch**: [fetchit](https://codeberg.org/nzuum/fetchit)
- **line editor**: [ble.sh](https://github.com/akinomyoga/ble.sh)
- **key remapper**: [keyd](https://github.com/rvaiya/keyd)
- **ls**: [lsd](https://github.com/lsd-rs/lsd)
- **cat / grep**: [bat](https://github.com/sharkdp/bat) and `batgrep` (`bat-extras`)
- **fuzzy finder**: [fzf](https://github.com/junegunn/fzf)

## Wallpapers

Mainly from:
- https://wallhaven.cc/tag/1
- https://www.rawpixel.com/board/1370820/camille-pissarro-public-domain-art-impressionism-high-resolution-art
