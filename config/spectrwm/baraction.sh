#!/bin/bash

# Hostname
hostname="${HOSTNAME:-$(hostname)}"

##############################
# RAM
##############################

memicon() {
  echo ""
}

mem() {
  read -r total used < <(free -m | awk '/^Mem:/ {print $2, $3}')

  if ((total > 0)); then
    percent=$((used * 100 / total))
    human=$(free -h | awk '/^Mem:/ {print $3}')
    echo "${percent}% (${human})"
  else
    echo "N/A"
  fi
}

##############################
# CPU
##############################

cpuicon() {
  echo ""
}

cpu() {
  read -r _ user nice system idle iowait irq softirq steal rest </proc/stat

  prev_idle=$((idle + iowait))
  prev_total=$((user + nice + system + idle + iowait + irq + softirq + steal))

  sleep 0.5

  read -r _ user nice system idle iowait irq softirq steal rest </proc/stat

  total=$((user + nice + system + idle + iowait + irq + softirq + steal))
  idle=$((idle + iowait))

  diff=$((total - prev_total))
  idle_diff=$((idle - prev_idle))

  if ((diff > 0)); then
    usage=$((100 * (diff - idle_diff) / diff))
  else
    usage=0
  fi

  echo "${usage}%"
}

##############################
# VOLUME
##############################

volicon() {
  if command -v pactl >/dev/null 2>&1 &&
    pactl get-sink-mute @DEFAULT_SINK@ >/dev/null 2>&1; then

    if pactl get-sink-mute @DEFAULT_SINK@ | grep -q yes; then
      echo ""
    else
      echo ""
    fi

  elif command -v amixer >/dev/null 2>&1; then

    if amixer get Master 2>/dev/null | grep -q '\[off\]'; then
      echo ""
    else
      echo ""
    fi

  else
    echo ""
  fi
}

vol() {
  if command -v pactl >/dev/null 2>&1 &&
    pactl get-sink-volume @DEFAULT_SINK@ >/dev/null 2>&1; then

    pactl get-sink-volume @DEFAULT_SINK@ |
      awk -F'/' 'NR==1 {gsub(/ /,"",$2); print $2; exit}'

  elif command -v amixer >/dev/null 2>&1; then

    amixer get Master 2>/dev/null |
      awk -F'[][]' '/%/ {print $2; exit}'

  else
    echo "N/A"
  fi
}

##############################
# NETWORK
##############################

networkicon() {
  if ip -o -4 addr show | grep -qE 'eth|enp'; then
    echo ""
  elif ip -o -4 addr show | grep -qE 'wlan|wlp'; then
    echo ""
  else
    echo "睊"
  fi
}

ipaddress() {
  ip -o -4 addr show |
    awk '$2 != "lo" {split($4,a,"/"); print a[1]; exit}'
}

vpnconnection() {
  if ip -o -4 addr show | grep -qE 'tun[0-9]'; then
    echo "ﱾ"
  else
    echo ""
  fi
}

##############################
# BATTERY
##############################

bat() {
  BATTERY="/sys/class/power_supply/BAT0"

  if [ -r "$BATTERY/capacity" ] && [ -r "$BATTERY/status" ]; then
    BATERIA=$(cat "$BATTERY/capacity")
    ESTADO=$(cat "$BATTERY/status")

    # Seleccionar icono según el porcentaje
    if [ "$BATERIA" -ge 80 ]; then
      ICONO=""
    elif [ "$BATERIA" -ge 60 ]; then
      ICONO=""
    elif [ "$BATERIA" -ge 40 ]; then
      ICONO=""
    elif [ "$BATERIA" -ge 20 ]; then
      ICONO=""
    else
      ICONO=""
    fi

    # Indicador de estado
    case "$ESTADO" in
    Charging)
      ESTADO=""
      ;;
    Full)
      ESTADO=""
      ;;
    Discharging)
      ESTADO=""
      ;;
    Not\ charging)
      ESTADO=""
      ;;
    *)
      ESTADO=""
      ;;
    esac

    echo "$ICONO ${BATERIA}% $ESTADO"
  else
    echo " N/A"
  fi
}
##############################
# CLOCK
##############################

clockicon() {
  CLOCK=$(date '+%I')

  case "$CLOCK" in
  01) icon="" ;;
  02) icon="" ;;
  03) icon="" ;;
  04) icon="" ;;
  05) icon="" ;;
  06) icon="" ;;
  07) icon="" ;;
  08) icon="" ;;
  09) icon="" ;;
  10) icon="" ;;
  11) icon="" ;;
  12) icon="" ;;
  *) icon="" ;;
  esac

  echo "$icon"
}

dateinfo() {
  date '+%b %d %Y (%a)'
}

clockinfo() {
  date '+%I:%M:%S%p'
}

##############################
# MAIN LOOP
##############################

SLEEP_SEC=2

while true; do
  printf '%s\n' "$(cpuicon) $(cpu) | $(memicon) $(mem) | $(volicon) $(vol) | $(networkicon) $(ipaddress) | $(vpnconnection) | $(bat)   "
  sleep "$SLEEP_SEC"

done
