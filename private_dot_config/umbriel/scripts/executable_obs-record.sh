#!/usr/bin/env bash
set -euo pipefail

if (( $# > 0 )) && [[ $1 != --check ]]; then
    echo "Usage: $0 [--check]" >&2
    exit 2
fi

fail() {
    notify-send -a Umbriel -t 4000 "OBS recording" "$1"
    exit 1
}

# OBS exposes its tray menu even when minimized. Both the bus name and the
# recording item's ID can change, so resolve them again on every key press.
bus=(busctl --user --timeout=1s --json=short)
services=$("${bus[@]}" list | jq -r '.[] | select(.process == "obs" and .name == .connection) | .name')
[[ -n $services ]] || fail "Open OBS Studio first."

for service in $services; do
    menu=("${bus[@]}" call "$service" /MenuBar com.canonical.dbusmenu)
    layout=$("${menu[@]}" GetLayout iias 0 1 3 label enabled visible 2>/dev/null) || continue
    item=$(jq -er '
        [.data[1][2][].data
         | select(.[1].enabled.data and .[1].visible.data)
         | select(.[1].label.data == "Start Recording" or .[1].label.data == "Stop Recording")]
        | select(length == 1) | .[0] | [.[0], .[1].label.data] | @tsv
    ' <<<"$layout") || fail "The recording command is unavailable in the OBS tray menu."

    read -r id label <<<"$item"
    if [[ ${1:-} == --check ]]; then
        echo "$label"
        exit 0
    fi
    "${menu[@]}" Event isvu "$id" clicked i 0 0 || fail "OBS did not respond to the recording shortcut."
    exit 0
done
fail "Check that the OBS system tray icon is enabled."
