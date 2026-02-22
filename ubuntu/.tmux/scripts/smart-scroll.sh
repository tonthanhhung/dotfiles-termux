#!/bin/bash
# Smart scrolling that exits copy mode when reaching the bottom

# Check if we're at the bottom of the scrollback
at_bottom=$(tmux display-message -p "#{scroll_position}")

if [ "$at_bottom" = "0" ]; then
    # Exit copy mode if at bottom
    tmux send-keys -X cancel
else
    # Otherwise, continue scrolling
    tmux send-keys -X scroll-down
fi
