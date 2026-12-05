#!/usr/bin/env bash

stamp=${XDG_RUNTIME_DIR:-/tmp}/waybar-power-menu.closed

pkill -f -- '^fuzzel .*--namespace=power-menu' && exit

# Clicking PWR makes fuzzel lose focus and close before this click handler runs,
# so a menu closed moments ago means the click was meant to close it.
if [[ -f $stamp ]] && (( $(date +%s%3N) - $(<"$stamp") < 300 )); then
    exit
fi

choice=$(printf 'Suspend\nRestart\nPoweroff\n' | fuzzel --dmenu \
    --namespace=power-menu --keyboard-focus=on-demand \
    --anchor=top-right --x-margin=6 --y-margin=6 \
    --hide-prompt \
    --lines=3 --line-height=28 --width=16 --horizontal-pad=24 --vertical-pad=16 --inner-pad=12 \
    --border-width=2 --border-color=84a0c6ff \
    --selection-color=00000000 --selection-text-color=89b8c2ff --selection-match-color=89b8c2ff)
date +%s%3N > "$stamp"

case $choice in
    Suspend) systemctl suspend ;;
    Restart) systemctl reboot ;;
    Poweroff) systemctl poweroff ;;
esac
