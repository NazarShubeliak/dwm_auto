#!/bin/sh
# Запускається самим dwm після старту (див. runAutostart у dwm.c).

"$HOME/.local/bin/dwm-status" &
"$HOME/.local/bin/battery-notify" &
dunst &
"$HOME/.local/bin/wallpaper"
