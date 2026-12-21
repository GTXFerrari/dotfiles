#!/bin/sh
# At 150% scale, native imv submits an odd-width fullscreen buffer to Umbriel.
# Let imv-dir select XWayland here and keep its usual backend elsewhere.
case ":${XDG_CURRENT_DESKTOP:-}:" in
    *:umbriel:*|*:Umbriel:*)
        if [ -n "${DISPLAY:-}" ]; then
            unset WAYLAND_DISPLAY
        fi
        ;;
esac
exec /usr/bin/imv-dir "$@"
