#!/usr/bin/env bash
set -euo pipefail

action=${1:-toggle}
case "$action" in
    start|toggle|show|hide) ;;
    *) printf 'Usage: %s [start|toggle|show|hide]\n' "$0" >&2; exit 2 ;;
esac

# Target only this Umbriel session, even if another desktop also uses wvkbd.
exec 9>"${UMBRIEL_SOCKET:?An Umbriel session is required}.wvkbd.lock"
flock 9
if pid=$(pgrep -n -u "$UID" --env "UMBRIEL_SOCKET=$UMBRIEL_SOCKET" -x wvkbd-deskintl); then
    case "$action" in
        toggle) kill -RTMIN "$pid" ;;
        show)   kill -USR2 "$pid" ;;
        hide)   kill -USR1 "$pid" ;;
    esac
elif [[ $action != hide ]]; then
    # Reserve space under windows and start hidden on login.
    options=(-H 360 -L 300 --fn 'Sans 16')
    if [[ $action == start ]]; then
        options+=(--hidden)
    fi
    exec /usr/bin/wvkbd-deskintl "${options[@]}" 9>&-
fi
