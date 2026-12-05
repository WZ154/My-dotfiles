#!/usr/bin/env bash

chosen=$(
  printf '%b\n' \
    '  Lock' \
    '󰒲  Suspend' \
    '󰍃  Logout' \
    '󰜉  Reboot' \
    '  Shutdown' \
    '󰜺  Cancel' |
    rofi -dmenu -i \
      -p "Power Menu" \
      -theme ~/.config/rofi/powermenu.rasi
)

case "$chosen" in
*Lock)
  loginctl lock-session
  ;;
*Suspend)
  loginctl suspend
  ;;
*Logout)
  pkill -TERM -u "$USER"
  ;;
*Reboot)
  loginctl reboot
  ;;
*Shutdown)
  loginctl poweroff
  ;;
*)
  exit 0
  ;;
esac
~
