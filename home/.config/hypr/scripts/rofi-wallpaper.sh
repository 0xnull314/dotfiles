#!/usr/bin/env bash
set -euo pipefail

theme="$HOME/.config/rofi/wallpaper.rasi"
wall_dir="${WALLPAPER_DIR:-$HOME/Pictures/Wallpapers}"
cache_dir="${XDG_CACHE_HOME:-$HOME/.cache}/hypr"
state_file="$cache_dir/last-wallpaper"

mkdir -p "$cache_dir"

if [[ ! -d "$wall_dir" ]]; then
  notify-send "Wallpapers" "No existe el directorio: $wall_dir" >/dev/null 2>&1 || true
  exit 1
fi

mapfile -t files < <(find "$wall_dir" -maxdepth 2 -type f \( -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.png' -o -iname '*.webp' \) | sort)

if [[ ${#files[@]} -eq 0 ]]; then
  notify-send "Wallpapers" "No se encontraron imágenes en $wall_dir" >/dev/null 2>&1 || true
  exit 1
fi

# Rofi muestra el nombre pero usa el icono (thumbnail) del archivo.
choice="$(
  for f in "${files[@]}"; do
    name="$(basename "$f")"
    printf '%s\0icon\x1f%s\n' "$name" "$f"
  done | rofi -dmenu -i -show-icons -p " " -theme "$theme" -theme-str 'entry { placeholder: "Buscar wallpaper"; }'
)"

[[ -z "${choice:-}" ]] && exit 0

selected=""
for f in "${files[@]}"; do
  if [[ "$(basename "$f")" == "$choice" ]]; then
    selected="$f"
    break
  fi
done

[[ -z "$selected" ]] && exit 1

# Aplica el wallpaper (awww). Si el daemon no está, intenta levantarlo.
if ! pgrep -x awww-daemon >/dev/null 2>&1; then
  awww-daemon >/dev/null 2>&1 &
  sleep 0.2
fi

awww img "$selected" --transition-type fade --transition-duration 1 --transition-fps 60 >/dev/null 2>&1 || awww img "$selected" >/dev/null 2>&1
printf '%s\n' "$selected" > "$state_file"

notify-send -i "$selected" "Wallpaper actualizado" "$(basename "$selected")" >/dev/null 2>&1 || true
