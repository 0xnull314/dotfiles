#!/usr/bin/env bash
# =============================================================================
# Inicia el stack de audio (PipeWire + WirePlumber + pipewire-pulse)
# Idempotente: se puede llamar en cada arranque sin duplicar procesos.
# =============================================================================
set -u

# Entorno de sesión (runit/elogind no exporta esto a los hijos de Hyprland)
export XDG_RUNTIME_DIR="${XDG_RUNTIME_DIR:-/run/user/$(id -u)}"

# Evita heredar un bus de sesión inválido (p. ej. al lanzarlo desde un sandbox)
if [ "${DBUS_SESSION_BUS_ADDRESS:-}" = "disabled:" ]; then
  unset DBUS_SESSION_BUS_ADDRESS
fi

start() {
  local name="$1"
  pgrep -x "$name" >/dev/null 2>&1 && return 0
  "$name" >/dev/null 2>&1 &
}

start pipewire

# Espera breve a que PipeWire cree su socket
for _ in $(seq 1 50); do
  [ -S "$XDG_RUNTIME_DIR/pipewire-0" ] && break
  sleep 0.1
done

start wireplumber
start pipewire-pulse
