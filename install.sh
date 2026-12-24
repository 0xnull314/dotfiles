#!/usr/bin/env bash
# ==============================================================================
# install.sh — Replica de sistema Artix Linux (runit) + dotfiles + tema Everforest
# Uso: ./install.sh [opciones]
# Requiere: Artix Linux recien instalado (base + base-devel), red y sudo.
# ==============================================================================
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
readonly SCRIPT_DIR
STAMP="$(date +%Y%m%d-%H%M%S)"
readonly STAMP

DRY_RUN=0
NO_AUR=0
NO_FLATPAK=0
NO_DEV=0
NO_SYSTEM=0
NO_ASSETS=0
FORCE=0
TARGET_USER_OPT=""

log()  { printf '\033[1;32m==>\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33mAVISO:\033[0m %s\n' "$*" >&2; }
die()  { printf '\033[1;31mERROR:\033[0m %s\n' "$*" >&2; exit 1; }

usage() {
  cat <<'EOF'
Uso: ./install.sh [opciones]

Opciones:
  --user USUARIO     Usuario destino (por defecto: quien invoca sudo)
  --no-aur           No instalar paquetes AUR (paru, mangowm, bennu, etc.)
  --no-flatpak       No instalar aplicaciones Flatpak
  --no-dev           No instalar toolchains Rust/Go ni paquetes npm/pip
  --no-system        No modificar /etc ni /usr/share (solo $HOME)
  --no-assets        No copiar temas, iconos ni fuentes (~250 MB)
  --force            Sobrescribir archivos existentes (siempre con respaldo)
  --dry-run          Mostrar lo que haria sin ejecutar cambios
  -h, --help         Mostrar esta ayuda

Variables de entorno opcionales:
  GIT_NAME, GIT_EMAIL   Nombre/correo para ~/.gitconfig (sin datos personales en el repo)
EOF
}

while (($#)); do
  case "$1" in
    --user)        TARGET_USER_OPT="${2:-}"; shift 2 ;;
    --no-aur)      NO_AUR=1; shift ;;
    --no-flatpak)  NO_FLATPAK=1; shift ;;
    --no-dev)      NO_DEV=1; shift ;;
    --no-system)   NO_SYSTEM=1; shift ;;
    --no-assets)   NO_ASSETS=1; shift ;;
    --force)       FORCE=1; shift ;;
    --dry-run)     DRY_RUN=1; shift ;;
    -h|--help)     usage; exit 0 ;;
    *) die "Opcion desconocida: $1 (usa --help)" ;;
  esac
done

run() {
  if ((DRY_RUN)); then
    printf '[dry-run] %s\n' "$*"
    return 0
  fi
  "$@"
}

SUDO=()
if ((EUID != 0)); then
  command -v sudo >/dev/null || die "Se requiere sudo para instalar paquetes y servicios"
  SUDO=(sudo)
fi

TARGET_USER="${TARGET_USER_OPT:-${SUDO_USER:-$(id -un)}}"
getent passwd "$TARGET_USER" >/dev/null || die "El usuario '$TARGET_USER' no existe"
TARGET_HOME="$(getent passwd "$TARGET_USER" | cut -d: -f6)"
TARGET_UID="$(getent passwd "$TARGET_USER" | cut -d: -f3)"
[[ -n "$TARGET_HOME" && -d "$TARGET_HOME" ]] || die "Home invalido para '$TARGET_USER': $TARGET_HOME"

# Abrir sudo una vez al inicio (no interactivo en --dry-run)
if ((EUID != 0 && !DRY_RUN)); then
  sudo -v || die "No se pudo obtener privilegios de sudo"
fi

as_user() {
  # Ejecuta un comando como TARGET_USER con su HOME correcto
  if ((DRY_RUN)); then
    printf '[dry-run] (como %s) %s\n' "$TARGET_USER" "$*"
    return 0
  fi
  sudo -u "$TARGET_USER" -H env HOME="$TARGET_HOME" USER="$TARGET_USER" bash -c "$*"
}

backup_path() {
  # $1 = ruta absoluta a respaldar; $2 = raiz de respaldos
  local dest="$1" backup_root="$2" rel
  rel="${dest#/}"
  mkdir -p "$backup_root/$(dirname "$rel")"
  cp -a "$dest" "$backup_root/$rel"
}

install_file() {
  # install_file ORIGEN DESTINO [MODO]
  local src="$1" dst="$2" mode="${3:-644}"
  [[ -f "$src" ]] || { warn "No existe $src, se omite"; return 0; }
  if [[ -e "$dst" ]]; then
    if cmp -s "$src" "$dst" && ((!FORCE)); then
      return 0
    fi
    backup_path "$dst" "${BACKUP_ROOT:?}"
  fi
  run install -Dm"$mode" "$src" "$dst"
}

enable_runit() {
  local svc="$1" target
  local link="/etc/runit/runsvdir/current/$svc"
  for target in "/etc/runit/sv/$svc" "/etc/runit/runsvdir/current/$svc"; do
    [[ -d "$target" || -L "$target" ]] || return 0
  done
  if [[ "$(readlink -f "$link" 2>/dev/null || true)" == "$(readlink -f "/etc/runit/sv/$svc")" ]]; then
    return 0
  fi
  log "Habilitando servicio runit: $svc"
  run ln -sfn "/etc/runit/sv/$svc" "$link"
}

log "=== Replica de sistema Artix Linux (runit) ==="
log "Usuario destino: $TARGET_USER (uid $TARGET_UID), HOME: $TARGET_HOME"
log "Directorio de dotfiles: $SCRIPT_DIR"
((DRY_RUN)) && warn "MODO DRY-RUN: no se realizaran cambios"

# ------------------------------------------------------------------------------
# 0. Verificaciones basicas del sistema
# ------------------------------------------------------------------------------
[[ -f /etc/artix-release ]] || warn "No se detecto /etc/artix-release: este script esta pensado para Artix Linux"
[[ -d /etc/runit/runsvdir/current ]] || die "No se detecto runit (/etc/runit/runsvdir/current)"
[[ -f "$SCRIPT_DIR/packages/native.txt" ]] || die "Falta packages/native.txt"
command -v pacman >/dev/null || die "No se encontro pacman"

BACKUP_ROOT="${TARGET_HOME}/.dotfiles-backup-${STAMP}"
mkdir -p "$BACKUP_ROOT" 2>/dev/null || true
if ((!DRY_RUN)); then
  mkdir -p "$TARGET_HOME/.local/bin" "$TARGET_HOME/.local/share" "$TARGET_HOME/.config"
  chown -R "$TARGET_USER" "$BACKUP_ROOT"
fi

# ------------------------------------------------------------------------------
# 1. Keyrings, pacman.conf y mirrorlists
# ------------------------------------------------------------------------------
log "[1/12] Configurando pacman (keyring, mirrorlist, pacman.conf)"
if ((!DRY_RUN)); then
  if [[ ! -d /etc/pacman.d/gnupg || ! -f /etc/pacman.d/gnupg/pubring.gpg ]]; then
    run pacman-key --init
    run pacman-key --populate artix
  fi
fi
if ((!NO_SYSTEM)); then
  install_file "$SCRIPT_DIR/etc/pacman.conf" /etc/pacman.conf
  install_file "$SCRIPT_DIR/etc/pacman.d/mirrorlist" /etc/pacman.d/mirrorlist
  install_file "$SCRIPT_DIR/etc/pacman.d/mirrorlist-arch" /etc/pacman.d/mirrorlist-arch
fi

# ------------------------------------------------------------------------------
# 2. Paquetes nativos (excluyendo AUR)
# ------------------------------------------------------------------------------
log "[2/12] Instalando paquetes nativos (pacman -Qqe)"
mapfile -t NATIVE_PKGS < <(grep -vxFf "$SCRIPT_DIR/packages/aur.txt" "$SCRIPT_DIR/packages/native.txt" | grep -vE '^\s*(#|$)' || true)
EXTRA_PKGS=(pipewire pipewire-alsa pipewire-pulse wireplumber sof-firmware rtkit
            wayland wayland-protocols libxkbcommon pixman fontconfig imlib2 harfbuzz)
if ((${#NATIVE_PKGS[@]})); then
  run "${SUDO[@]}" pacman -S --needed --noconfirm --noprogressbar "${NATIVE_PKGS[@]}" "${EXTRA_PKGS[@]}"
fi

# ------------------------------------------------------------------------------
# 3. AUR (paru + aplicaciones foraneas)
# ------------------------------------------------------------------------------
if ((NO_AUR)); then
  log "[3/12] AUR omitido (--no-aur)"
else
  log "[3/12] Instalando AUR (paru + 5 aplicaciones)"
  if ! command -v paru >/dev/null; then
    log "Arrancando paru desde AUR (makepkg)"
    if ((!DRY_RUN)); then
      TMP_PARU="$(mktemp -d)"
      chown "$TARGET_USER:$TARGET_USER" "$TMP_PARU"
      as_user "git clone --depth 1 https://aur.archlinux.org/paru.git '$TMP_PARU/paru' && cd '$TMP_PARU/paru' && makepkg -si --noconfirm --noprogressbar"
      rm -rf "$TMP_PARU"
    fi
  fi
  mapfile -t AUR_PKGS < <(grep -vxE '^\s*(#|paru|$)' "$SCRIPT_DIR/packages/aur.txt" || true)
  if ((${#AUR_PKGS[@]})); then
    as_user "paru -S --needed --noconfirm --noprogressbar --skipreview ${AUR_PKGS[*]}"
  fi
fi

# ------------------------------------------------------------------------------
# 4. Servicios runit
# ------------------------------------------------------------------------------
log "[4/12] Habilitando servicios runit"
for svc in udevd dbus elogind NetworkManager acpid alsa bluetoothd sddm tlp agetty-tty1 agetty-tty2 agetty-tty3 agetty-tty4 agetty-tty5 agetty-tty6; do
  enable_runit "$svc"
done

# ------------------------------------------------------------------------------
# 5. Audio: ALSA (runit) + PipeWire de sesion (SOF ES8336)
# ------------------------------------------------------------------------------
log "[5/12] Configurando audio (ALSA + PipeWire/Wireplumber)"
run "${SUDO[@]}" usermod -aG audio "$TARGET_USER"
if ((!DRY_RUN)); then
  if [[ -f /var/lib/alsa/asound.state ]]; then
    run "${SUDO[@]}" alsactl restore || warn "No se pudo restaurar asound.state"
  fi
  if [[ -f "$TARGET_HOME/.config/mango/scripts/session.sh" ]]; then
    chmod +x "$TARGET_HOME/.config/mango/scripts/session.sh"
  fi
fi

# ------------------------------------------------------------------------------
# 6. Configuracion del sistema (/etc, udev, sysctl, UFW, SDDM)
# ------------------------------------------------------------------------------
if ((NO_SYSTEM)); then
  log "[6/12] Configuracion de sistema omitida (--no-system)"
else
  log "[6/12] Aplicando /etc (sysctl, udev, SDDM, UFW)"
  install_file "$SCRIPT_DIR/etc/sysctl.d/99-mango.conf" /etc/sysctl.d/99-mango.conf
  install_file "$SCRIPT_DIR/etc/local.d/mango-sysctl.start" /etc/local.d/mango-sysctl.start 755
  install_file "$SCRIPT_DIR/etc/udev/rules.d/60-weylus.rules" /etc/udev/rules.d/60-weylus.rules
  install_file "$SCRIPT_DIR/etc/sddm.conf" /etc/sddm.conf

  if ((!DRY_RUN)); then
    sysctl -p /etc/sysctl.d/99-mango.conf >/dev/null 2>&1 || true
    udevadm control --reload-rules 2>/dev/null || true
    getent group uinput >/dev/null || groupadd uinput
  fi
  run "${SUDO[@]}" usermod -aG network,vboxusers,video,storage,optical,input,audio,wheel,uinput "$TARGET_USER"

  # Tema SDDM "silent" (no incluido en los repositorios oficiales)
  if [[ -d "$SCRIPT_DIR/usr/share/sddm/themes/silent" ]]; then
    log "Instalando tema SDDM silent"
    if ((!DRY_RUN)); then
      backup_path /usr/share/sddm/themes/silent "$BACKUP_ROOT"
    fi
    run cp -a "$SCRIPT_DIR/usr/share/sddm/themes/silent" /usr/share/sddm/themes/
  fi

  # Reglas de UFW para Weylus (1701/9001)
  if command -v ufw >/dev/null; then
    run "${SUDO[@]}" ufw allow 1701/tcp >/dev/null
    run "${SUDO[@]}" ufw allow 9001/tcp >/dev/null
    if ((!DRY_RUN)) && [[ -z "${SSH_CONNECTION:-}" ]] && ! grep -q '^Status: active' < <(ufw status); then
      run "${SUDO[@]}" ufw --force enable || warn "No se pudo activar UFW"
    elif [[ -n "${SSH_CONNECTION:-}" ]]; then
      warn "Conexion SSH detectada: UFW no se activa automaticamente (reglas 1701/9001 anadidas)"
    fi
  fi
fi

# ------------------------------------------------------------------------------
# 7. Dotfiles de $HOME (sustituyendo %HOME%, %UID%, %GIT_NAME%, %GIT_EMAIL%)
# ------------------------------------------------------------------------------
log "[7/12] Copiando dotfiles a $TARGET_HOME"
GIT_NAME="${GIT_NAME:-$(getent passwd "$TARGET_USER" | cut -d: -f5 | cut -d, -f1)}"
GIT_NAME="${GIT_NAME:-$TARGET_USER}"
HOST_NAME="$(cat /etc/hostname 2>/dev/null || echo localhost)"
GIT_EMAIL="${GIT_EMAIL:-$TARGET_USER@$HOST_NAME}"
if ((!DRY_RUN)); then
  python3 - "$SCRIPT_DIR/home" "$TARGET_HOME" "$BACKUP_ROOT" "$TARGET_HOME" "$TARGET_UID" \
      "$(id -g "$TARGET_USER")" "$GIT_NAME" "$GIT_EMAIL" "$FORCE" <<'PY'
import os, shutil, sys
(src_root, dst_root, backup_root, home, uid, gid,
 git_name, git_email, force) = sys.argv[1:]
uid, gid, force = int(uid), int(gid), force == "1"

def chown(path):
    try:
        os.chown(path, uid, gid)
    except PermissionError:
        pass

def is_binary(data: bytes) -> bool:
    return b"\0" in data[:4096]

count = 0
for root, dirs, files in os.walk(src_root, followlinks=True):
    rel = os.path.relpath(root, src_root)
    out_dir = dst_root if rel == "." else os.path.join(dst_root, rel)
    os.makedirs(out_dir, exist_ok=True)
    chown(out_dir)
    for name in files:
        src = os.path.join(root, name)
        dst = os.path.join(out_dir, name)
        if os.path.islink(src):
            if os.path.lexists(dst):
                os.unlink(dst)
            os.symlink(os.readlink(src), dst)
            chown(dst)
            count += 1
            continue
        data = open(src, "rb").read()
        if not is_binary(data):
            text = data.decode("utf-8", errors="surrogateescape")
            for k, v in (("%HOME%", home), ("%UID%", uid),
                         ("%GIT_NAME%", git_name), ("%GIT_EMAIL%", git_email)):
                text = text.replace(k, v)
            data = text.encode("utf-8", errors="surrogateescape")
        if os.path.exists(dst):
            if open(dst, "rb").read() == data and not force:
                continue
            bdst = os.path.join(backup_root, os.path.relpath(dst, "/"))
            os.makedirs(os.path.dirname(bdst), exist_ok=True)
            shutil.copy2(dst, bdst)
        with open(dst, "wb") as f:
            f.write(data)
        shutil.copymode(src, dst)
        chown(dst)
        count += 1
print(f"    {count} archivos instalados/enlazados en {dst_root}")
PY
  # Scripts ejecutables
  chmod +x "$TARGET_HOME/.config/mango/scripts/"*.sh "$TARGET_HOME/.config/waybar/scripts/power" 2>/dev/null || true
  # Estado del wallpaper activo
  mkdir -p "$TARGET_HOME/.cache/mango"
  printf '%s\n' "$TARGET_HOME/Pictures/Wallpapers/wallhaven-1q2zd1.jpg" > "$TARGET_HOME/.cache/mango/last-wallpaper"
  chown -R "$TARGET_USER" "$TARGET_HOME/.cache/mango"
else
  printf '[dry-run] copiar %s/home -> %s con sustitucion de placeholders\n' "$SCRIPT_DIR" "$TARGET_HOME"
fi

# ------------------------------------------------------------------------------
# 8. Temas, iconos y fuentes
# ------------------------------------------------------------------------------
if ((NO_ASSETS)); then
  log "[8/12] Temas/iconos/fuentes omitidos (--no-assets)"
else
  log "[8/12] Instalando temas, iconos y fuentes (~250 MB)"
  for d in themes icons fonts; do
    if [[ -d "$SCRIPT_DIR/local/share/$d" ]]; then
      run cp -a "$SCRIPT_DIR/local/share/$d" "$TARGET_HOME/.local/share/"
    fi
  done
  if ((!DRY_RUN)); then
    chown -R "$TARGET_USER" "$TARGET_HOME/.local/share"
    as_user "fc-cache -f >/dev/null 2>&1 || true"
    for icon_dir in "$TARGET_HOME"/.local/share/icons/*/; do
      [[ -f "${icon_dir}index.theme" ]] && gtk-update-icon-cache -f -t "$icon_dir" >/dev/null 2>&1 || true
    done
  fi
fi

# ------------------------------------------------------------------------------
# 9. st-wl (terminal Wayland compilado con configuracion personalizada)
# ------------------------------------------------------------------------------
log "[9/12] Compilando st-wl (terminal por defecto de Mango)"
if ((!DRY_RUN)); then
  ST_DIR="$TARGET_HOME/.local/src/st-wl"
  if [[ ! -d "$ST_DIR/.git" ]]; then
    as_user "mkdir -p '$TARGET_HOME/.local/src' && git clone --depth 1 https://github.com/marchaesen/st-wl.git '$ST_DIR'"
  fi
  install_file "$SCRIPT_DIR/local/st-wl/config.def.h" "$ST_DIR/config.def.h"
  chown -R "$TARGET_USER" "$ST_DIR"
  if command -v make >/dev/null; then
    (cd "$ST_DIR" && make clean >/dev/null 2>&1 || true && make -j2 >/dev/null && make install >/dev/null)
    fc-cache -f >/dev/null 2>&1 || true
  else
    warn "make no disponible; no se compilo st-wl"
  fi
else
  printf '[dry-run] clonar st-wl, copiar config.def.h y make install\n'
fi

# ------------------------------------------------------------------------------
# 10. Flatpak (Sober / Vinegar)
# ------------------------------------------------------------------------------
if ((NO_FLATPAK)); then
  log "[10/12] Flatpak omitido (--no-flatpak)"
else
  log "[10/12] Instalando Flatpaks (flathub)"
  if command -v flatpak >/dev/null; then
    run flatpak remote-add --if-not-exists flathub https://flathub.org/repo/flathub.flatpakrepo
    while read -r app; do
      [[ -n "$app" ]] || continue
      run flatpak install -y flathub "$app"
    done < "$SCRIPT_DIR/packages/flatpak.txt"
  else
    warn "flatpak no esta instalado, se omite"
  fi
fi

# ------------------------------------------------------------------------------
# 11. Plugins Neovim, dconf, toolchains dev (Rust/Go/npm/pip)
# ------------------------------------------------------------------------------
log "[11/12] Plugins de Neovim, dconf y herramientas de desarrollo"
if ((!DRY_RUN)); then
  if command -v nvim >/dev/null; then
    as_user "nvim --headless '+Lazy! sync' +qa >/dev/null 2>&1" || warn "Lazy! sync fallo (revisalo con nvim +Lazy)"
  fi
  if command -v dconf >/dev/null && [[ -f "$SCRIPT_DIR/dconf/dconf.dump" ]]; then
    as_user "dbus-run-session -- dconf load / < '$SCRIPT_DIR/dconf/dconf.dump'" || warn "No se pudo cargar dconf"
  fi
fi

if ((!NO_DEV)); then
  # Rust (rustup)
  if [[ ! -x "$TARGET_HOME/.cargo/bin/rustup" ]] && command -v curl >/dev/null; then
    log "Instalando rustup (perfil minimal)"
    if ((!DRY_RUN)); then
      as_user "curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y --profile minimal"
    fi
  fi
  # Go 1.24.5 en ~/.local/opt/go
  GO_VER="1.24.5"
  if [[ ! -x "$TARGET_HOME/.local/opt/go/bin/go" ]]; then
    log "Instalando Go $GO_VER en $TARGET_HOME/.local/opt/go"
    if ((!DRY_RUN)); then
      TMP_GO="$(mktemp -d)"
      curl -fsSL "https://go.dev/dl/go${GO_VER}.linux-amd64.tar.gz" -o "$TMP_GO/go.tar.gz"
      as_user "mkdir -p '$TARGET_HOME/.local/opt' && tar -C '$TARGET_HOME/.local/opt' -xzf '$TMP_GO/go.tar.gz'"
      rm -rf "$TMP_GO"
    fi
  fi
  # Accesos directos en ~/.local/bin (ya en PATH via .zshrc)
  if ((!DRY_RUN)); then
    for b in go gofmt gopls cargo rustc rustup rust-analyzer; do
      for candidate in "$TARGET_HOME/.local/opt/go/bin/$b" "$TARGET_HOME/.cargo/bin/$b"; do
        if [[ -x "$candidate" && ! -e "$TARGET_HOME/.local/bin/$b" ]]; then
          ln -s "$candidate" "$TARGET_HOME/.local/bin/$b"
        fi
      done
    done
    chown -R "$TARGET_USER" "$TARGET_HOME/.local/bin" "$TARGET_HOME/.cargo" "$TARGET_HOME/.local/opt"
  fi
  # npm global (excluyendo npm, provisto por pacman)
  if command -v npm >/dev/null; then
    mapfile -t NPM_PKGS < <(grep -vE '^\s*(#|npm@|$)' "$SCRIPT_DIR/packages/npm-global.txt" || true)
    ((${#NPM_PKGS[@]})) && as_user "npm install -g --no-audit --no-fund ${NPM_PKGS[*]}" || warn "npm install global fallo"
  fi
  # pip usuario
  if command -v python3 >/dev/null && [[ -f "$SCRIPT_DIR/packages/pip-user.txt" ]]; then
    as_user "python3 -m pip install --user --break-system-packages -r '$SCRIPT_DIR/packages/pip-user.txt'" \
      || as_user "python3 -m pip install --user -r '$SCRIPT_DIR/packages/pip-user.txt'" \
      || warn "pip install usuario fallo"
  fi
fi

# ------------------------------------------------------------------------------
# 12. Resumen final
# ------------------------------------------------------------------------------
log "[12/12] Verificacion y resumen"
if ((!DRY_RUN)); then
  printf '  Usuario:          %s (grupos: %s)\n' "$TARGET_USER" "$(id -nG "$TARGET_USER")"
  printf '  Shell:            %s\n' "$(getent passwd "$TARGET_USER" | cut -d: -f7)"
  printf '  Paquetes nativos: %s explicitos\n' "$(pacman -Qqe | wc -l)"
  printf '  AUR:              %s\n' "$(pacman -Qqm | wc -l)"
  printf '  Servicios runit:  %s\n' "$(ls -1 /etc/runit/runsvdir/current | wc -l)"
  printf '  Terminal st-wl:   %s\n' "$(command -v st-wl || echo 'NO COMPILADO')"
  printf '  Respaldo previo:  %s\n' "$BACKUP_ROOT"
fi
cat <<EOF

Listo. Para entrar al entorno replicado:
  1. Cierra sesion y selecciona "Mango" en SDDM (tema silent).
  2. Al iniciar sesion, ~/.config/mango/scripts/session.sh arranca
     PipeWire + Wireplumber + pipewire-pulse + xdg-desktop-portal-wlr.
  3. Verifica audio:  wpctl status   |   wpctl set-volume @DEFAULT_AUDIO_SINK@ 50%
  4. Si el codec SOF ES8336 queda en silencio, guarda el estado con:
       sudo alsactl store   (y reinicia el servicio 'alsa')
  5. Configura tu nombre/correo de Git si no usaste GIT_NAME/GIT_EMAIL:
       git config --global user.name "Tu Nombre"
       git config --global user.email "tu@correo"
  6. Si agregaste mas wallpapers a ~/Pictures/Wallpapers, Super+W los listara.

Nota: ~/.config/opencode, ~/.config/zen, ~/.local/share/keyrings, historiales,
credenciales y otros datos personales NO se incluyen en este repo a proposito.
EOF
