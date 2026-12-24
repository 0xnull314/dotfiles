#!/usr/bin/env bash
set -u

RUNTIME="${XDG_RUNTIME_DIR:-/run/user/$(id -u)}"
export XDG_RUNTIME_DIR="$RUNTIME"
export XDG_CURRENT_DESKTOP="${XDG_CURRENT_DESKTOP:-mango}"
export XDG_SESSION_TYPE="${XDG_SESSION_TYPE:-wayland}"
export WAYLAND_DISPLAY="${WAYLAND_DISPLAY:-wayland-0}"

addr="${DBUS_SESSION_BUS_ADDRESS:-}"
case "$addr" in
unix:path=*) bus_path="${addr#unix:path=}" ;;
*) bus_path="" ;;
esac
if [[ -z "$bus_path" || ! -S "$bus_path" ]]; then
  bus_path="$RUNTIME/bus"
  [[ -S "$bus_path" ]] || dbus-daemon --session --address="unix:path=$bus_path" --fork --nopidfile >/dev/null 2>&1 || true
  export DBUS_SESSION_BUS_ADDRESS="unix:path=$bus_path"
fi

pgrep -x pipewire >/dev/null 2>&1 || nohup pipewire >/dev/null 2>&1 &
for _ in $(seq 1 50); do
  [[ -S "$RUNTIME/pipewire-0" ]] && break
  sleep 0.1
done
pgrep -x wireplumber >/dev/null 2>&1 || nohup wireplumber >/dev/null 2>&1 &
pgrep -x pipewire-pulse >/dev/null 2>&1 || nohup pipewire-pulse >/dev/null 2>&1 &

pgrep -f '^/usr/lib/xdg-desktop-portal( |$)' >/dev/null 2>&1 || nohup /usr/lib/xdg-desktop-portal >/dev/null 2>&1 &
for _ in $(seq 1 30); do
  busctl --user list 2>/dev/null | grep -q 'org.freedesktop.portal.Desktop' && break
  sleep 0.1
done
pgrep -f '^/usr/lib/xdg-desktop-portal-wlr' >/dev/null 2>&1 || nohup /usr/lib/xdg-desktop-portal-wlr >/dev/null 2>&1 &

exit 0
