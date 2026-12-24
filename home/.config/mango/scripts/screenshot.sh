#!/usr/bin/env bash
set -u

dir="${HOME}/Pictures/Screenshots"
mkdir -p "$dir"

case "${1:-area}" in
  area)
    f="$dir/captura_$(date +%Y-%m-%d_%H-%M-%S).png"
    g="$(slurp)" || exit 0
    [ -n "$g" ] || exit 0
    grim -g "$g" "$f" || exit 1
    wl-copy < "$f"
    notify-send -i "$f" "Captura guardada" "$(basename "$f") (copiada al portapapeles)"
    ;;
  full)
    f="$dir/pantalla_$(date +%Y-%m-%d_%H-%M-%S).png"
    grim "$f" || exit 1
    wl-copy < "$f"
    notify-send -i "$f" "Captura completa" "$(basename "$f") (copiada al portapapeles)"
    ;;
  clip)
    g="$(slurp)" || exit 0
    [ -n "$g" ] || exit 0
    grim -g "$g" - | wl-copy
    notify-send "Captura al portapapeles" "Area copiada lista para pegar"
    ;;
esac
