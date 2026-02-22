#!/usr/bin/env bash
# =============================================================
# Termux + PRoot-Distro Ubuntu Dotfiles — Install Script
# =============================================================
# Run this INSIDE proot-distro ubuntu:
#   proot-distro login ubuntu -- bash /path/to/install.sh
#
# Installs:
#   1. Ubuntu (proot) side configs  → /root/
#   2. /usr/local/bin/tmux wrapper  → escapes proot to native tmux
#   3. Native Termux snippets       → ~/.zshrc, ~/.bashrc, ~/.tmux.conf
# =============================================================

set -euo pipefail
REPO_DIR="$(cd "$(dirname "$0")" && pwd)"
TERMUX_HOME="/data/data/com.termux/files/home"
MARKER="# Auto-login to proot Ubuntu"

info()  { echo -e "\033[34m[INFO]\033[0m  $*"; }
ok()    { echo -e "\033[32m[OK]\033[0m    $*"; }
warn()  { echo -e "\033[33m[WARN]\033[0m  $*"; }

# ------------------------------------------------------------------
# 1. Ubuntu side: symlink files from ubuntu/ → /root/
# ------------------------------------------------------------------
info "Installing Ubuntu-side configs to $HOME ..."

link() {
  local src="$REPO_DIR/ubuntu/$1"
  local dst="$HOME/$1"
  mkdir -p "$(dirname "$dst")"
  if [ -e "$dst" ] && [ ! -L "$dst" ]; then
    warn "Backing up $dst → ${dst}.bak"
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
link .config/fish/config.fish
link .config/fish/functions/tmux.fish

chmod +x "$REPO_DIR"/ubuntu/.tmux/scripts/*.sh
ok "tmux scripts marked executable"

# ------------------------------------------------------------------
# 2. /usr/local/bin/tmux wrapper (proot → native Termux tmux bridge)
# ------------------------------------------------------------------
info "Installing /usr/local/bin/tmux wrapper ..."
cp "$REPO_DIR/ubuntu/usr-local-bin/tmux" /usr/local/bin/tmux
chmod +x /usr/local/bin/tmux
ok "Installed /usr/local/bin/tmux"

# ------------------------------------------------------------------
# 3. Termux native: .bashrc auto-login snippet
# ------------------------------------------------------------------
info "Checking Termux ~/.bashrc ..."
TBASHRC="$TERMUX_HOME/.bashrc"

if [ ! -f "$TBASHRC" ]; then
  warn "$TBASHRC not found — creating it"
  touch "$TBASHRC"
fi

if grep -q "$MARKER" "$TBASHRC"; then
  ok "Auto-login snippet already in $TBASHRC — skipping"
else
  info "Appending auto-login snippet to $TBASHRC ..."
  echo "" >> "$TBASHRC"
  cat "$REPO_DIR/termux-native/bash.bashrc" >> "$TBASHRC"
  ok "Appended to $TBASHRC"
fi

# ------------------------------------------------------------------
# 4. Termux native: .zshrc auto-login snippet (must be at top)
# ------------------------------------------------------------------
info "Checking Termux ~/.zshrc ..."
TZSHRC="$TERMUX_HOME/.zshrc"

if [ ! -f "$TZSHRC" ]; then
  warn "$TZSHRC not found — creating it"
  touch "$TZSHRC"
fi

if grep -q "$MARKER" "$TZSHRC"; then
  ok "Auto-login snippet already in $TZSHRC — skipping"
else
  info "Prepending auto-login snippet to $TZSHRC ..."
  TMP=$(mktemp)
  cat "$REPO_DIR/termux-native/zsh-snippet.zsh" > "$TMP"
  echo "" >> "$TMP"
  cat "$TZSHRC" >> "$TMP"
  mv "$TMP" "$TZSHRC"
  ok "Prepended to $TZSHRC"
fi

# ------------------------------------------------------------------
# 5. Termux native: .tmux.conf (copy to Termux home for tmux server)
# ------------------------------------------------------------------
info "Copying .tmux.conf to Termux home ..."
cp "$REPO_DIR/termux-native/tmux.conf" "$TERMUX_HOME/.tmux.conf"
ok "Copied to $TERMUX_HOME/.tmux.conf"

# ------------------------------------------------------------------
# 6. Tmux plugin check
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
    ok "Plugin installed: $name"
  else
    warn "Missing plugin: $name"
    warn "  → git clone https://github.com/$plugin $dest"
  fi
done

echo ""
ok "All done! Open a new Termux session to test auto-login."
ok "Inside proot, type 'tmux' to launch native Termux tmux."
