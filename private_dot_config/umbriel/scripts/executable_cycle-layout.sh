#!/usr/bin/env bash
set -euo pipefail

umbriel msg workspace-set-layout toggle scrolling dwindle master stacking
layout=$(umbriel workspaces --json | jq -er '.[] | select(.focused) | .layout')
notify-send -a Umbriel -u low -t 1500 -e "Layout: ${layout^}"
