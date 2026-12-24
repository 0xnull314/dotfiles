#!/usr/bin/env bash
set -u

export XDG_RUNTIME_DIR="${XDG_RUNTIME_DIR:-/run/user/$(id -u)}"

if [ -z "${DBUS_SESSION_BUS_ADDRESS:-}" ] || [ "${DBUS_SESSION_BUS_ADDRESS}" = "disabled:" ]; then
  bus="$XDG_RUNTIME_DIR/bus"
  if [ -S "$bus" ]; then
    export DBUS_SESSION_BUS_ADDRESS="unix:path=$bus"
  fi
fi

start() {
  local name="$1"
  pgrep -x "$name" >/dev/null 2>&1 && return 0
  "$name" >/dev/null 2>&1 &
}

start pipewire

for _ in $(seq 1 50); do
  [ -S "$XDG_RUNTIME_DIR/pipewire-0" ] && break
  sleep 0.1
done

start wireplumber
start pipewire-pulse
