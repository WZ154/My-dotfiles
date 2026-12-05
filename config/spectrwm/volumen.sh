#!/bin/sh

while true; do SALIDA=$(wpctl get-volume @DEFAULT_AUDIO_SINK@ 2>/dev/null)

if [ -n "$SALIDA" ]; then VOLUMEN=(echo"SALIDA" | awk '{printf "%d", $2 * 100}')

if echo "$SALIDA" | grep -q MUTED; then
  ICONO="󰝟"
  ESTADO="MUTE"
elif [ "$VOLUMEN" -ge 70 ]; then
  ICONO=""
  ESTADO=""
elif [ "$VOLUMEN" -ge 30 ]; then
  ICONO=""
  ESTADO=""
else
  ICONO=""
  ESTADO=""
fi

echo "$ICONO ${VOLUMEN}% $ESTADO"

else echo " N/A" fi

sleep 2 done
