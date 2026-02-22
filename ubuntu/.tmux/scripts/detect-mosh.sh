#!/bin/bash
# Detect if the current session is over mosh

# Check if SSH_CONNECTION contains mosh-server or if MOSH_CONNECTION is set
if [[ -n "$MOSH_CONNECTION" ]] || pgrep -f "mosh-server" > /dev/null 2>&1; then
    echo "mosh"
else
    echo "ssh"
fi
