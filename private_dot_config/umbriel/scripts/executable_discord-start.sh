#!/usr/bin/env bash
set -euo pipefail

# --start-minimized hides Discord in the tray. Let Umbriel minimize its window
# instead, so the taskbar can restore it on the Steam workspace.
discord &

# Ignore the small updater splash and dialogs. Stop after the first main
# window so restoring it or launching Discord manually works normally.
exec 3< <(exec umbriel subscribe windows)
watcher=$!
trap 'kill "$watcher" 2>/dev/null || true' EXIT
deadline=$((SECONDS + 60))
while (( SECONDS < deadline )) && IFS= read -r -t "$((deadline - SECONDS))" event <&3; do
    id=$(jq -r 'first(.data[] | select(.app_id == "discord" and .parent == ""
        and .minimizable and .w >= 500) | .id) // empty' <<<"$event")
    [[ -n $id ]] || continue
    umbriel msg window-minimize "$id" && exit 0
done
