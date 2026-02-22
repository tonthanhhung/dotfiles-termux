#!/usr/bin/env bash
# =============================================================
# Termux + PRoot-Distro Ubuntu Dotfiles — Install Script
# =============================================================
# Run this INSIDE proot-distro ubuntu (proot-distro login ubuntu)
# It installs:
#   1. Ubuntu-side configs  →  /root/
#   2. Native Termux snippet →  /data/data/com.termux/files/usr/etc/bash.bashrc
# =============================================================

set -euo pipefail
REPO_DIR="$(cd "$(dirname "$0")" && pwd)"
TERMUX_ETC="/data/data/com.termux/files/usr/etc"
MARKER="# Auto-login to proot Ubuntu"

info()  { echo -e "\033[34m[INFO]\033[0m  $*"; }
ok()    { echo -e "\033[32m[OK]\033[0m    $*"; }
warn()  { echo -e "\033[33m[WARN]\033[0m  $*"; }

# ------------------------------------------------------------------
# 1. Ubuntu-side: symlink files from ubuntu/ → $HOME
# ------------------------------------------------------------------
info "Installing Ubuntu-side configs to $HOME ..."

link() {
  local src="$REPO_DIR/ubuntu/$1"
  local dst="$HOME/$1"
  mkdir -p "$(dirname "$dst")"
  if [ -e "$dst" ] && [ ! -L "$dst" ]; then
    warn "Backing up existing $dst → ${dst}.bak"
    mv "$dst" "${dst}.bak"
  fi
  ln -sf "$src" "$dst"
  ok "Linked $dst"
}

link .tmux.conf
link .tmux/scripts/claude-token-status.sh
link .tmux/scripts/window-picker.sh
link .tmux/scripts/preview-window.sh
link .tmux/scripts/insert-window.sh
link .tmux/scripts/smart-scroll.sh
link .tmux/scripts/detect-mosh.sh
link .config/nvim/init.lua

# Make all tmux scripts executable
chmod +x "$REPO_DIR"/ubuntu/.tmux/scripts/*.sh
ok "Scripts marked executable"

# ------------------------------------------------------------------
# 2. Native Termux side: append proot auto-login to bash.bashrc
# ------------------------------------------------------------------
info "Checking native Termux bash.bashrc ..."

BASHRC="$TERMUX_ETC/bash.bashrc"

if [ ! -f "$BASHRC" ]; then
  warn "Termux bash.bashrc not found at $BASHRC — skipping native setup"
  warn "You may be running outside proot-distro access to Termux files."
else
  if grep -q "$MARKER" "$BASHRC"; then
    ok "Proot auto-login already present in $BASHRC — skipping"
  else
    info "Appending proot auto-login snippet to $BASHRC ..."
    cat "$REPO_DIR/termux-native/bash.bashrc" >> "$BASHRC"
    ok "Appended to $BASHRC"
  fi
fi

# ------------------------------------------------------------------
# 3. Tmux plugin check
# ------------------------------------------------------------------
info "Checking tmux plugins ..."
PLUGINS=(
  "tmux-plugins/tmux-resurrect"
  "tmux-plugins/tmux-continuum"
  "tmux-plugins/tmux-open"
  "tmux-plugins/tmux-urlview"
  "catppuccin/tmux"
)
for plugin in "${PLUGINS[@]}"; do
  name="${plugin##*/}"
  dest="$HOME/.tmux/plugins/$name"
  if [ -d "$dest" ]; then
    ok "Plugin already installed: $name"
  else
    warn "Missing plugin: $name  →  run: git clone https://github.com/$plugin $dest"
  fi
done

echo ""
ok "Done! Restart tmux (tmux kill-server && tmux) to apply changes."
