#!/usr/bin/env bash
set -euo pipefail

window=$(umbriel focused-window --json | jq -ec 'select(.id != null) | {id, pinned}')
umbriel msg window-toggle-pinned

# Check the same window even if focus moved during the toggle.
message=$(umbriel windows --json | jq -r --argjson before "$window" '
    .[] | select(.id == $before.id and .pinned != $before.pinned)
    | if .pinned then "Window pinned" else "Window unpinned" end
')
if [[ -n $message ]]; then
    notify-send -a Umbriel -u low -t 1500 -e "$message"
fi
