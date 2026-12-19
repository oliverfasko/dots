#!/usr/bin/env bash
set -euo pipefail

# Arch-based dotfiles installer

DOTS_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKUP_DIR="$HOME/.dotfiles-backup-$(date +%Y%m%d-%H%M%S)"
BACKED_UP=0

USE_NVIM_BASE=0
INSTALL_PACKAGES=1
SETUP_KEYD=1
LINK_VSCODE=1

usage() {
    cat <<EOF
Usage: ./install.sh [options]

Options:
  --nvim-base     Link nvim-base/ instead of the full nvim/ config
  --no-packages   Skip pacman packages and source builds (ble.sh, fetchit)
  --no-keyd       Skip installing /etc/keyd/default.conf and enabling keyd
  --no-vscode     Skip linking VSCode/settings.json
  -h, --help      Show this help message
EOF
}

while (($#)); do
    case "$1" in
        --nvim-base)   USE_NVIM_BASE=1 ;;
        --no-packages) INSTALL_PACKAGES=0 ;;
        --no-keyd)     SETUP_KEYD=0 ;;
        --no-vscode)   LINK_VSCODE=0 ;;
        -h|--help)     usage; exit 0 ;;
        *)
            printf 'Unknown option: %s\n\n' "$1" >&2
            usage >&2
            exit 1
            ;;
    esac
    shift
done

info() { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33mwarn:\033[0m %s\n' "$*" >&2; }
err()  { printf '\033[1;31merror:\033[0m %s\n' "$*" >&2; exit 1; }

# --- Pre-flight checks -------------------------------------------------------
if [[ $EUID -eq 0 ]]; then
    err "Do not run this script as root. Run it as your regular user (sudo will be used where needed)."
fi

if ! command -v pacman >/dev/null 2>&1; then
    err "This installer currently supports Arch-based distributions only (pacman not found)."
fi

# --- Packages ----------------------------------------------------------------
install_packages() {
    local pkgs=(
        # Desktop / WM
        i3-wm
        picom
        rofi
        nitrogen
        flameshot
        kitty
        firefox
        xclip
        libnotify
        ttf-dejavu
        ttf-nerd-fonts-symbols

        # Rofi smart launcher
        libqalculate
        translate-shell
        python

        # Shell & CLI tools
        bash
        gawk
        git
        base-devel
        pkgconf
        lua54
        lsd
        bat
        bat-extras
        fzf
        ripgrep
        fd
        tmux

        # Editor
        neovim
    )

    if ((SETUP_KEYD)); then
        pkgs+=(keyd)
    fi

    if ((! USE_NVIM_BASE)); then
        pkgs+=(
            clang
            gdb
            nodejs
            npm
            unzip
        )
    fi

    info "Installing Arch packages via pacman..."
    sudo pacman -S --needed --noconfirm "${pkgs[@]}"
}

install_blesh() {
    if [[ -f "$HOME/.local/share/blesh/ble.sh" ]]; then
        info "ble.sh already installed, skipping."
        return
    fi

    info "Installing ble.sh to ~/.local/share/blesh..."
    local tmp
    tmp="$(mktemp -d)"
    trap 'rm -rf "$tmp"' RETURN

    git clone --recursive --depth 1 --shallow-submodules https://github.com/akinomyoga/ble.sh.git "$tmp/ble.sh"
    make -C "$tmp/ble.sh" install PREFIX="$HOME/.local"
}

install_fetchit() {
    if command -v fetchit >/dev/null 2>&1 || [[ -x "$HOME/.local/bin/fetchit" ]]; then
        info "fetchit already installed, skipping."
        return
    fi

    info "Building and installing fetchit to ~/.local/bin/fetchit..."
    local tmp lua_pc="lua54"
    tmp="$(mktemp -d)"
    trap 'rm -rf "$tmp"' RETURN

    if ! pkg-config --exists "$lua_pc" 2>/dev/null; then
        lua_pc="lua"
    fi

    git clone --depth 1 https://codeberg.org/nzuum/fetchit.git "$tmp/fetchit"
    make -C "$tmp/fetchit" \
        CFLAGS="-I$(pkg-config --variable=includedir "$lua_pc") -I src" \
        LIBS="$(pkg-config --libs "$lua_pc")"

    install -Dm755 "$tmp/fetchit/build/fetchit" "$HOME/.local/bin/fetchit"
    if [[ ! -d "$HOME/.config/fetchit" && -d "$tmp/fetchit/config" ]]; then
        mkdir -p "$HOME/.config/fetchit"
        cp -r "$tmp/fetchit/config/." "$HOME/.config/fetchit/"
    fi
}

# --- Symlinking --------------------------------------------------------------
link_path() {
    local src="$1"
    local dst="$2"

    mkdir -p "$(dirname "$dst")"

    if [[ -L "$dst" && "$(readlink -f "$dst")" == "$(readlink -f "$src")" ]]; then
        info "Already linked: $dst"
        return
    fi

    if [[ -e "$dst" || -L "$dst" ]]; then
        local rel="${dst#"$HOME"/}"
        local backup_target="$BACKUP_DIR/$rel"
        mkdir -p "$(dirname "$backup_target")"
        mv "$dst" "$backup_target"
        BACKED_UP=1
        warn "Backed up existing $dst -> $backup_target"
    fi

    ln -s "$src" "$dst"
    info "Linked $dst -> $src"
}

link_configs() {
    info "Linking dotfiles..."

    chmod +x "$DOTS_DIR/rofi/scripts/smart.sh"

    link_path "$DOTS_DIR/.bashrc" "$HOME/.bashrc"
    link_path "$DOTS_DIR/.color"  "$HOME/.color"
    link_path "$DOTS_DIR/i3"      "$HOME/.config/i3"
    link_path "$DOTS_DIR/picom"   "$HOME/.config/picom"
    link_path "$DOTS_DIR/rofi"    "$HOME/.config/rofi"
    link_path "$DOTS_DIR/tmux"    "$HOME/.config/tmux"

    if ((USE_NVIM_BASE)); then
        link_path "$DOTS_DIR/nvim-base" "$HOME/.config/nvim"
    else
        link_path "$DOTS_DIR/nvim" "$HOME/.config/nvim"
    fi

    if ((LINK_VSCODE)); then
        link_path "$DOTS_DIR/VSCode/settings.json" "$HOME/.config/Code/User/settings.json"
    fi
}

# --- keyd --------------------------------------------------------------------
setup_keyd() {
    info "Installing /etc/keyd/default.conf and enabling keyd..."
    if [[ -f /etc/keyd/default.conf ]] && ! cmp -s "$DOTS_DIR/keyd/default.conf" /etc/keyd/default.conf; then
        sudo cp /etc/keyd/default.conf "/etc/keyd/default.conf.bak.$(date +%Y%m%d-%H%M%S)"
        warn "Backed up existing /etc/keyd/default.conf"
    fi

    sudo install -Dm644 "$DOTS_DIR/keyd/default.conf" /etc/keyd/default.conf
    sudo systemctl enable --now keyd
    sudo keyd reload || true
}

# --- Main --------------------------------------------------------------------
if ((INSTALL_PACKAGES)); then
    install_packages
    install_blesh
    install_fetchit
fi

link_configs

if ((SETUP_KEYD)); then
    setup_keyd
fi

echo ""
info "Done!"
if ((BACKED_UP)); then
    info "Previous configs were backed up to: $BACKUP_DIR"
fi
if ! command -v yay >/dev/null 2>&1; then
    warn "'yay' is not installed (used by the 'update' alias in .bashrc)."
fi
if ((! USE_NVIM_BASE)); then
    echo "Next steps:"
    echo "  1. Reload your shell: source ~/.bashrc"
    echo "  2. Open nvim to let vim.pack install plugins (requires Neovim 0.12+)"
    echo "  3. Install LSP/DAP tools in nvim:"
    echo "     :MasonInstall ruff basedpyright json-lsp marksman vtsls clangd cpptools prettier"
else
    echo "Next steps:"
    echo "  1. Reload your shell: source ~/.bashrc"
    echo "  2. Open nvim to let vim.pack install plugins (requires Neovim 0.12+)"
fi
