# dotfiles-termux

Personal dotfiles for **Termux + proot-distro Ubuntu** on Android.

## What's in here

### `termux-native/`
Config snippets for the **native Termux** shell (runs outside proot).

| File | Installs to | Purpose |
|------|-------------|---------|
| `zsh-snippet.zsh` | prepended to `~/.zshrc` | Auto-login to proot Ubuntu on new Termux session; handles tmux flag handoff |
| `bash.bashrc` | appended to `~/.bashrc` | Same logic for bash sessions |
| `tmux.conf` | `~/.tmux.conf` (Termux home) | tmux config for the native Termux tmux server |

### `ubuntu/`
Config files for **proot Ubuntu** (mirroring `/root/` inside proot).

| File | Purpose |
|------|---------|
| `.tmux.conf` | tmux config (Catppuccin mocha, Ctrl+a prefix, Claude token status bar) |
| `.tmux/scripts/claude-token-status.sh` | Queries Anthropic OAuth API for 5h/7d usage in tmux status bar |
| `.tmux/scripts/window-picker.sh` | fzf window switcher |
| `.tmux/scripts/insert-window.sh` | Insert tmux window at index |
| `.tmux/scripts/preview-window.sh` | Preview pane helper |
| `.tmux/scripts/smart-scroll.sh` | Smart scroll in copy mode |
| `.tmux/scripts/detect-mosh.sh` | Detect mosh connections |
| `.config/fish/config.fish` | Fish shell config (git aliases, fzf bindings, starship prompt) |
| `.config/fish/functions/tmux.fish` | `tmux` function: escapes proot to start native Termux tmux |
| `.config/nvim/init.lua` | Neovim kickstart config |
| `usr-local-bin/tmux` | `/usr/local/bin/tmux` wrapper: bridges proot → native Termux tmux |

## How it works

```
New Termux session
      │
      ▼
  .zshrc / .bashrc
      │
      ├─ IN_UBUNTU set? → skip (already in proot)
      ├─ TMUX set?      → skip (tmux handles proot via default-command)
      │
      └─ neither set → proot-distro login ubuntu
                              │
                              ▼
                        fish shell (proot Ubuntu)
                              │
                    type "tmux" (not in tmux)
                              │
                              ▼
                    fish tmux function:
                      touch .want_tmux flag
                      exit  ← exits fish → exits proot
                              │
                              ▼
                    .zshrc sees .want_tmux flag
                      rm flag
                      exec tmux  ← native Termux tmux
                              │
                              ▼
                    tmux default-command:
                      proot-distro login ubuntu
                    → every window/pane = proot Ubuntu fish
```

## tmux status bar

The right side of the tmux status bar shows Claude API usage:
- `5h:28%` — 5-hour rolling usage window
- `7d:0%` — 7-day usage window  
- `⏱3h45m` — time until 5h window resets
- Color: 🟢 green (<50%) → 🟠 orange (50-80%) → 🔴 red (>80%)

Reads from `~/.pi/agent/auth.json` or proot Ubuntu's equivalent.

## Install

Run from inside proot Ubuntu:

```bash
proot-distro login ubuntu
cd ~
git clone git@github.com:tonthanhhung/dotfiles-termux.git
cd dotfiles-termux
bash install.sh
```

## tmux plugins (installed separately)

```bash
git clone https://github.com/tmux-plugins/tmux-resurrect ~/.tmux/plugins/tmux-resurrect
git clone https://github.com/tmux-plugins/tmux-continuum ~/.tmux/plugins/tmux-continuum
git clone https://github.com/tmux-plugins/tmux-open ~/.tmux/plugins/tmux-open
git clone https://github.com/tmux-plugins/tmux-urlview ~/.tmux/plugins/tmux-urlview
git clone https://github.com/catppuccin/tmux ~/.tmux/plugins/tmux
```
