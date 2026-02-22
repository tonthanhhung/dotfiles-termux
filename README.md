# dotfiles-termux

Termux + PRoot-Distro (Ubuntu) dotfiles — configs and scripts that are specific
to an Android Termux environment and **won't work on macOS**.

For the main cross-platform dotfiles (nvim, fish, starship, gh, tig …) see
→ **[tonthanhhung/dotfiles](https://github.com/tonthanhhung/dotfiles)**

---

## How the Environment Works

```
Android (physical device)
└── Termux app
    ├── Native Termux shell  (bash, /data/data/com.termux/files/…)
    │   └── auto-login →  proot-distro login ubuntu  (on every new session)
    │
    └── PRoot-Distro: Ubuntu 25.10   ← you live here
        ├── tmux server               (started inside proot)
        │   ├── pane 1 (fish shell)
        │   ├── pane 2 (nvim)
        │   └── pane N …
        ├── fish + starship
        ├── nvim (Termux binary, Android linker)
        └── git  (Termux binary, Android linker)
```

### Key quirk: two git binaries

| Binary | Linker | Works with nvim LD_PRELOAD? |
|---|---|---|
| `/usr/bin/git` | glibc (Linux) | ❌ crashes — libm.so is a GNU ld script |
| `/data/data/com.termux/files/usr/bin/git` | Android Bionic | ✅ compatible |

Nvim is launched via a Termux wrapper that sets:
```sh
LD_PRELOAD=".../libluajit.so"   # Android/Bionic binary
```
This LD_PRELOAD is inherited by every child process. The system git (`/usr/bin/git`)
picks it up, tries to load the Bionic libluajit.so via glibc's linker, and crashes
with `invalid ELF header` on `/lib/aarch64-linux-gnu/libm.so`.

The fix (already in `init.lua`):
```lua
-- init.lua — before lazy.nvim bootstrap
vim.env.PATH = '/data/data/com.termux/files/usr/bin:' .. vim.env.PATH
```
This makes nvim (and all plugins) always call Termux's own git.

---

## What's in This Repo

```
dotfiles-termux/
├── README.md
├── install.sh
│
├── termux-native/
│   └── bash.bashrc          # Snippet appended to Termux's bash.bashrc
│                            # → auto-login to proot-distro ubuntu
│
└── ubuntu/                  # Files that live in /root inside proot ubuntu
    ├── .tmux.conf           # Termux-tuned tmux config (see differences below)
    ├── .tmux/
    │   └── scripts/
    │       ├── claude-token-status.sh   # Status bar: Claude API 5h/7d usage
    │       ├── window-picker.sh         # fzf pane/window switcher (Prefix+w)
    │       ├── preview-window.sh        # Helper: capture pane for fzf preview
    │       ├── insert-window.sh         # Insert window at index (Prefix+M+N)
    │       ├── smart-scroll.sh          # Exit copy-mode when reaching bottom
    │       └── detect-mosh.sh           # Detect mosh vs ssh session
    └── .config/
        └── nvim/
            └── init.lua     # Full nvim config with Termux git PATH fix
```

---

## Differences from the macOS dotfiles

### `.tmux.conf`

| Setting | macOS dotfiles | This repo (Termux) |
|---|---|---|
| `default-command` | not set (uses $SHELL) | **commented out** — proot-distro refuses to run as root or inside PRoot |
| status-right script path | `/usr/local/bin/…` | `/data/data/com.termux/files/…` |
| Script shebangs | `#!/bin/bash` | `#!/data/data/com.termux/files/usr/bin/bash` |
| Claude token cache | `/tmp/…` | `/data/data/com.termux/files/usr/tmp/…` |

### `init.lua` (nvim)

Extra block at the top of the lazy.nvim bootstrap section:
```lua
-- Ensure Termux git is preferred over system git
-- The nvim wrapper sets LD_PRELOAD=libluajit.so (Android/Bionic binary).
-- When system /usr/bin/git is spawned it inherits LD_PRELOAD and crashes
-- because glibc's libm.so is a linker script, not an ELF.
-- Termux's git is also an Android binary and is fully compatible.
vim.env.PATH = '/data/data/com.termux/files/usr/bin:' .. vim.env.PATH
```

### `termux-native/bash.bashrc`

Added to `/data/data/com.termux/files/usr/etc/bash.bashrc`:
```bash
# Auto-login to proot Ubuntu (skip if already inside, or inside tmux)
if [ -z "$IN_UBUNTU" ] && [ -z "$TMUX" ]; then
  export IN_UBUNTU=1
  exec proot-distro login ubuntu
fi
```
- `$IN_UBUNTU` — prevents re-entering proot when already inside it
- `$TMUX` — skips auto-login inside tmux (tmux server lives in native Termux;
  panes get their shell from `$SHELL`, not from bash.bashrc)

---

## Fresh Install

### Prerequisites

Install these in **native Termux** first (before proot):

```bash
# In native Termux
pkg update && pkg upgrade
pkg install proot-distro git

# Create and enter the ubuntu distro
proot-distro install ubuntu
proot-distro login ubuntu
```

Inside proot-distro ubuntu:

```bash
# Essential tools
apt update && apt install -y \
  fish tmux neovim git curl wget fzf ripgrep eza jq

# Install bun (for some tools)
curl -fsSL https://bun.sh/install | bash

# Install starship
curl -sS https://starship.rs/install.sh | sh
```

### Install These Dotfiles

```bash
# Inside proot-distro ubuntu
cd ~
git clone https://github.com/tonthanhhung/dotfiles-termux.git ~/dotfiles-termux
cd ~/dotfiles-termux
chmod +x install.sh
./install.sh
```

### Install Tmux Plugins

```bash
# Catppuccin theme (custom fork used by this config)
git clone https://github.com/catppuccin/tmux ~/.tmux/plugins/tmux

# Session persistence
git clone https://github.com/tmux-plugins/tmux-resurrect ~/.tmux/plugins/tmux-resurrect
git clone https://github.com/tmux-plugins/tmux-continuum ~/.tmux/plugins/tmux-continuum

# URL handling
git clone https://github.com/tmux-plugins/tmux-open ~/.tmux/plugins/tmux-open
git clone https://github.com/tmux-plugins/tmux-urlview ~/.tmux/plugins/tmux-urlview
```

### Set fish as default shell inside proot

```bash
# Inside proot-distro ubuntu
which fish          # e.g. /usr/bin/fish
chsh -s /usr/bin/fish
```

### Start tmux

```bash
tmux
```

On next Termux session open, you'll be auto-logged into proot Ubuntu and dropped
straight into your fish + tmux environment.

---

## Tmux Key Bindings (Termux-specific notes)

Prefix = `Ctrl+a`

| Key | Action |
|---|---|
| `Prefix h` | Split pane horizontally |
| `Prefix v` | Split pane vertically |
| `Prefix w` | fzf pane/window picker with preview |
| `Prefix t` | Toggle zoom, then move to next pane |
| `Prefix Space` | Toggle horizontal/vertical layout |
| `Prefix r` | Enter resize mode (arrow keys to resize, q/Esc to exit) |
| `Prefix R` | Renumber windows sequentially |
| `Prefix m + N` | Swap current window to position N |
| `Prefix M + N` | Insert current window at position N (shifts others) |
| `Prefix j + N` | Join current pane to window N |
| `Prefix \` | Fish popup in current directory |
| `Alt+h/j/k/l` | Navigate panes without prefix |
| `v` (copy mode) | Begin selection |
| `y` (copy mode) | Copy selection |
| `/` (copy mode) | Search forward |
| `?` (copy mode) | Search backward |

---

## Claude Token Status Bar

The right side of the tmux status bar shows your Claude API usage:

```
5h:23%  7d:41%  ⏱2h15m
```

- **5h** — 5-hour rolling window utilisation
- **7d** — 7-day rolling window utilisation  
- **⏱** — time until 5h window resets

Colours: green < 50%, orange 50–80%, red ≥ 80%

The script reads auth from `~/.pi/agent/auth.json` or
`~/.local/share/opencode/auth.json` (proot side first, then native Termux).
Cached for 5 minutes to avoid hammering the API.

---

## Updating

```bash
cd ~/dotfiles-termux
git pull
./install.sh   # re-runs safely (symlinks are idempotent)
```
