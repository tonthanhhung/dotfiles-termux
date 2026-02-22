#!/bin/bash

# Insert window at specific position (shifts other windows down)
TARGET=$1

if [ -z "$TARGET" ]; then
    echo "Usage: tmux-insert-window <target_index>"
    exit 1
fi

# Get current window index
CURRENT=$(tmux display-message -p '#{window_index}')

# Move current window to high index first
tmux move-window -t 999

# Move to target position (shifts others down)
tmux move-window -t $TARGET

# Renumber windows to close gaps
tmux move-window -r
