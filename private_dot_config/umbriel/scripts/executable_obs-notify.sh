#!/usr/bin/env bash
set -euo pipefail

logs=${XDG_CONFIG_HOME:-$HOME/.config}/obs-studio/logs
[[ -d $logs && -S ${UMBRIEL_SOCKET:-} ]] || exit 0
exec 9>"$UMBRIEL_SOCKET.obs-notify.lock"
flock -n 9 || exit 0

# Watch the directory so a new OBS session gets picked up automatically.
# Stop watching at logout, even if another desktop keeps the user session alive.
exec 8< <(exec inotifywait -mq -e modify,delete_self --format '%w%f' "$logs" "$UMBRIEL_SOCKET" 9>&-)
watcher=$!
trap 'kill "$watcher" 2>/dev/null || true' EXIT

# Start at EOF. Only advance past complete lines, counting bytes for tail.
export LC_ALL=C
declare -A offsets
for file in "$logs"/*.txt; do
    [[ -f $file ]] || continue
    offsets[$file]=$(stat -c %s -- "$file")
done

while IFS= read -r file <&8; do
    [[ $file != "$UMBRIEL_SOCKET" && -d $logs ]] || break
    [[ $file == *.txt && -f $file && ! -L $file ]] || continue
    offset=${offsets[$file]:-0}
    while IFS= read -r line; do
        offset=$((offset + ${#line} + 1))
        case "$line" in
            ??:??:??.???": ==== Recording Start ==="*) message="🔴 Recording started" ;;
            ??:??:??.???": ==== Recording Stop ==="*)  message="⏹️ Recording stopped" ;;
            *) continue ;;
        esac
        LC_ALL=C.UTF-8 notify-send -a "OBS Studio" -i com.obsproject.Studio -t 2500 -e "$message" || true
    done < <(tail -c "+$((offset + 1))" -- "$file")
    offsets[$file]=$offset
done
