#!/usr/bin/env bash
set -u

export XDG_RUNTIME_DIR="${XDG_RUNTIME_DIR:-/run/user/$(id -u)}"
export DBUS_SESSION_BUS_ADDRESS="${DBUS_SESSION_BUS_ADDRESS:-unix:path=$XDG_RUNTIME_DIR/bus}"

dir="${HOME}/Videos/Recordings"
mkdir -p "$dir"

if pgrep -x wf-recorder >/dev/null 2>&1; then
  pkill -INT -x wf-recorder
  notify-send "Grabación" "Grabación detenida y guardada en $dir" >/dev/null 2>&1 || true
  exit 0
fi

if ! command -v wf-recorder >/dev/null 2>&1; then
  notify-send "Grabación" "wf-recorder no está instalado. Instálalo con: sudo pacman -S wf-recorder" >/dev/null 2>&1 || true
  exit 1
fi

file="$dir/grabacion_$(date +%Y-%m-%d_%H-%M-%S).mp4"

case "${1:-toggle}" in
  full)
    wf-recorder -f "$file" >/dev/null 2>&1 & disown
    ;;
  *)
    geom="$(slurp 2>/dev/null)" || exit 0
    [ -n "$geom" ] || exit 0
    wf-recorder -g "$geom" -f "$file" >/dev/null 2>&1 & disown
    ;;
esac

notify-send "Grabación" "Grabando... vuelve a pulsar SUPER+Print para detener" >/dev/null 2>&1 || true
