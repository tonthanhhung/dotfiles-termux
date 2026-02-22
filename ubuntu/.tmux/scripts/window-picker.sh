#!/bin/bash
# Pane picker with fzf and preview - shows all panes with window layout preview

export PATH="/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin:$PATH"
export COLORTERM=truecolor

current=$(tmux display-message -p '#{session_name}:#{window_index}.#{pane_index}')
pos=1
i=1
lines=""

# Build list of all panes across all windows
while IFS='|' read -r pane_target window_index window_name pane_index pane_title pane_current_path pane_active window_active num_panes pane_cmd; do
    # Format: "[index] window_name [pane/total]: info"
    info="[$window_index] $window_name"
    [[ "$num_panes" -gt 1 ]] && info="$info [$pane_index/$num_panes]"

    # Show pane path or command if available
    if [[ -n "$pane_current_path" ]]; then
        short_path="${pane_current_path/#$HOME/~}"
        info="$info: $short_path"
    fi
    [[ -n "$pane_cmd" ]] && info="$info - $pane_cmd"

    # Mark active window/pane
    if [[ "$window_active" == "1" && "$pane_active" == "1" ]]; then
        info="$info \033[32m[active]\033[0m"
    elif [[ "$pane_active" == "1" ]]; then
        info="$info \033[33m[current pane]\033[0m"
    fi

    lines+="$pane_target\t$info"$'\n'
    [[ "$pane_target" == "$current" ]] && pos=$i
    ((i++))
done < <(tmux list-panes -a -F '#{session_name}:#{window_index}.#{pane_index}|#{window_index}|#{window_name}|#{pane_index}|#{pane_title}|#{pane_current_path}|#{pane_active}|#{window_active}|#{window_panes}|#{pane_current_command}')

lines="${lines%$'\n'}"

# Use fzf to select pane with preview showing the pane content
script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
selected=$(echo -e "$lines" | fzf --tmux 90%,90% \
    --layout=reverse \
    --ansi \
    --sync \
    --prompt="Switch to pane: " \
    --header="Select a pane | Enter: switch | Ctrl-D/U: scroll preview" \
    --preview="$script_dir/preview-window.sh {1}" \
    --preview-window=right,60% \
    --bind='ctrl-d:preview-half-page-down' \
    --bind='ctrl-u:preview-half-page-up' \
    --bind="start:pos($pos)" \
    --delimiter='\t' \
    --with-nth=2)

if [[ -n "$selected" ]]; then
    # Extract target (first field before tab)
    target="${selected%%	*}"
    # Switch to window first, then select pane
    tmux switch-client -t "$target"
fi
