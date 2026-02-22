#!/usr/bin/env bash
# Preview a single pane with colors preserved

pane_target=$1

# Capture with escape sequences (-e) and print to stdout (-p)
# fzf preview supports ANSI/truecolor natively
tmux capture-pane -ep -t "$pane_target" 2>/dev/null
