# ============================================================
# Native Termux bash.bashrc additions
# Append this to /data/data/com.termux/files/usr/etc/bash.bashrc
#
# What it does:
#   - Auto-logins into proot-distro Ubuntu every time you open
#     a new Termux session (tab, window, external keyboard shortcut)
#   - Skips login if already inside proot ($IN_UBUNTU is set)
#   - Skips login if inside tmux ($TMUX is set) — tmux server
#     runs in native Termux context; panes open via default-shell
# ============================================================

# Auto-login to proot Ubuntu (skip if already inside, or inside tmux)
if [ -z "$IN_UBUNTU" ] && [ -z "$TMUX" ]; then
  export IN_UBUNTU=1
  exec proot-distro login ubuntu
fi
