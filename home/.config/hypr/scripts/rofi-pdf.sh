#!/usr/bin/env bash
set -euo pipefail

theme="$HOME/.config/rofi/pdf.rasi"
pdf_dir="${PDF_DIR:-$HOME/Documents/PDF}"

if [[ ! -d "$pdf_dir" ]]; then
  mkdir -p "$pdf_dir"
fi

mapfile -t files < <(find "$pdf_dir" -maxdepth 3 -type f -iname '*.pdf' | sort)

if [[ ${#files[@]} -eq 0 ]]; then
  notify-send "PDFs" "No hay archivos .pdf en $pdf_dir" >/dev/null 2>&1 || true
  exit 0
fi

choice="$(
  for f in "${files[@]}"; do
    name="$(basename "$f")"
    printf '%s\0icon\x1fapplication-pdf\n' "$name"
  done | rofi -dmenu -i -p " " -theme "$theme" -theme-str 'entry { placeholder: "Buscar PDF"; }'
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

# Abrir con zathura (preferido), fallback a xdg-open
if command -v zathura >/dev/null 2>&1; then
  zathura "$selected" >/dev/null 2>&1 & disown
else
  xdg-open "$selected" >/dev/null 2>&1 & disown
fi
