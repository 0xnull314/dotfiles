# Dotfiles + script de replicación (Artix Linux / runit)

Snapshot completo del sistema actual: dotfiles, configuraciones, temas, iconos,
fuentes, paquetes y servicios. El objetivo es que al clonar este repo en una
instalación nueva de **Artix Linux (runit)**, `./install.sh` deje la máquina
prácticamente idéntica: paquetes nativos y AUR, window manager Mango, audio,
SDDM, sysctl/udev/UFW, terminal `st-wl`, Neovim, zsh/Powerlevel10k y estética
Everforest.

---

## 1. Análisis del sistema original

### Hardware y recursos
| Componente | Detalle |
|---|---|
| CPU | Intel Celeron N4020 (2 núcleos / 2 hilos, 1.10–2.80 GHz, UHD Graphics 600) |
| RAM | 3.6 GiB |
| Swap | 4 GiB (partición swap en eMMC, `vm.swappiness=10`) |
| Almacenamiento | eMMC 58.5 G (`mmcblk0p1` ESP vfat 512 M, `p2` swap 4 G, `p3` ext4 54 G) |
| Uso disco | `/` 43 G / 53 G (85 %): `/usr` 6.6 G, `/var` 4.1 G, `/home` 32 G |
| Pantalla | `eDP-1` 1366×768 @ 60 Hz, backlight `/sys/class/backlight/intel_backlight` |
| Wi‑Fi | USB Realtek `0bda:d723` (NetworkManager) |
| Audio | Códec **SOF ES8336** (`sof-firmware`), ruta `alsa_output.pci-0000_00_0e.0-platform-sof-essx8336.HiFi__Speaker__sink` |
| Térmica | ~59 °C en `thermal_zone4`, sin batería (solo AC, `tlp` activo) |

### Sistema operativo y sesión
- **Artix Linux rolling**, kernel `7.3.9-artix1-1`, **init runit**
  (`/etc/runit/runsvdir/current`).
- **SDDM** con tema `silent` (`/etc/sddm.conf`, `qtvirtualkeyboard`), sesión
  Wayland **Mango** (`mangowm-git`, `/usr/share/wayland-sessions/mango.desktop`).
- Usuario `null` (uid 1000), shell `/usr/bin/zsh`, grupos:
  `network,vboxusers,video,storage,optical,input,audio,wheel,uinput`.
- Repos pacman: `system`, `world`, `galaxy` (Artix) + `extra` (Arch),
  `ParallelDownloads = 5`, `ILoveCandy`.
- **160 paquetes nativos explícitos** + **6 AUR** + **2 Flatpak**.

### Servicios runit habilitados
`udevd`, `dbus`, `elogind`, `NetworkManager`, `acpid`, `alsa`, `bluetoothd`,
`sddm`, `tlp`, `agetty-tty1..6` (y `logind.disabled -> ../../sv/logind`).

### Audio
- **Nivel sistema**: `alsa-utils-runit` restaura `/var/lib/alsa/asound.state`
  al arrancar; firmware `sof-firmware` para el códec ES8336.
- **Nivel usuario**: `pipewire` + `wireplumber` + `pipewire-pulse` +
  `pipewire-alsa`, iniciados automáticamente por
  `~/.config/mango/scripts/session.sh` (llamado desde `mango/autostart.conf`),
  junto con `xdg-desktop-portal` / `xdg-desktop-portal-wlr`.

### Tema / estética (Everforest)
- Paleta `#141617`, `#a7c080`, `#d3c6aa`; GTK `Everforest-BL-MB-Dark`,
  iconos `Gruvbox-Plus-Dark`, cursor `Bibata-Modern-Classic`.
- Fuentes locales: `JetBrainsMono Nerd Font Mono`, `Monocraft`,
  `iosevka-nerd-font`, `FiraCode Nerd Font Mono`, `NotoSansMonoCJKhk-VF.ttf`.
- Wallpaper activo: `Pictures/Wallpapers/wallhaven-1q2zd1.jpg`.
- `dconf dump /` saneado (sin direcciones MAC ni dispositivos Bluetooth).

### Red / permisos especiales
- UFW: TCP `1701` y `9001` para Weylus (`~/.config/weylus/weylus.toml`).
- udev `60-weylus.rules`: `KERNEL=="uinput", MODE="0660", GROUP="uinput"`.
- sysctl `99-mango.conf`: `vm.swappiness=10`, `vm.vfs_cache_pressure=50`
  (aplicado también por `/etc/local.d/mango-sysctl.start`).

---

## 2. Estructura del repositorio

```
dotfiles/
├── install.sh               # Instalador automatizado e idempotente
├── README.md
├── .gitignore               # Evita subir secretos/caches por accidente
├── packages/
│   ├── native.txt           # 160 paquetes explícitos de pacman (sin AUR)
│   ├── aur.txt              # 6 paquetes AUR
│   ├── flatpak.txt          # Sober, Vinegar
│   ├── npm-global.txt       # LSPs, prettier, etc.
│   └── pip-user.txt         # black, ruff, evdev
├── home/                    # Se copia a $HOME (con sustitución de placeholders)
│   ├── .zshrc .p10k.zsh .gitconfig .Xresources .gtkrc-2.0 .tmux.conf ...
│   ├── .cargo/env
│   ├── .config/             # mango, waybar, rofi, nvim, hypr, dunst, yazi,
│   │                        # zathura, gtk-*, fastfetch, weylus, zsh_plugins, ...
│   ├── .tmux/themes/everforest.conf
│   └── Pictures/Wallpapers/ # Wallpapers activos únicamente
├── local/
│   ├── share/themes/        # Everforest-BL-MB-Dark
│   ├── share/icons/         # Bibata-Modern-Classic, Gruvbox-Plus-Dark/Light
│   ├── share/fonts/         # Fuentes Nerd/Monocraft/Noto CJK
│   └── st-wl/config.def.h   # Personalización del terminal st-wl
├── etc/                     # pacman.conf, mirrorlists, sysctl, udev, sddm.conf
├── usr/share/sddm/themes/silent/  # Tema SDDM personalizado
└── dconf/dconf.dump         # Ajustes GTK/cursor/iconos/sonido
```

### Placeholders
Los archivos de texto usan `%HOME%`, `%UID%`, `%GIT_NAME%` y `%GIT_EMAIL%` en
lugar de `/home/null`, `/run/user/1000` o el correo personal. `install.sh`
sustituye todos al copiar, por lo que funciona con cualquier usuario.

---

## 3. Instalación en una PC clonada

1. Instalar **Artix Linux base + runit** (arranque EFI, usuario normal con sudo,
   `base` y `base-devel`). Conectarse a la red.
2. Clonar este repo y ejecutar:
   ```bash
   git clone <URL-DEL-REPO> ~/dotfiles
   cd ~/dotfiles
   ./install.sh
   ```
   Opcionalmente: `GIT_NAME="Tu Nombre" GIT_EMAIL="tu@correo" ./install.sh`.
3. Reiniciar / cerrar sesión, elegir **Mango** en SDDM (tema `silent`) e
   iniciar sesión.
4. Verificar:
   ```bash
   wpctl status
   pacman -Qqe | wc -l
   ls /etc/runit/runsvdir/current
   st-wl -v
   nvim --headless '+Lazy! status' +qa
   ```

### Opciones de `install.sh`
| Opción | Efecto |
|---|---|
| `--user USUARIO` | Usuario destino (por defecto quien invoca sudo) |
| `--no-aur` | Omite paru y los paquetes AUR |
| `--no-flatpak` | Omite Sober/Vinegar |
| `--no-dev` | Omite rustup, Go 1.24.5, npm global y pip usuario |
| `--no-system` | No toca `/etc` ni `/usr/share` |
| `--no-assets` | No copia temas/iconos/fuentes (~250 MB) |
| `--force` | Sobrescribe archivos existentes (siempre hace respaldo) |
| `--dry-run` | Muestra el plan sin modificar nada |

El instalador es **idempotente**: cada archivo previo que cambia se respalda en
`~/.dotfiles-backup-<fecha>/` antes de reemplazarlo.

---

## 4. Exclusiones intencionales (privacidad)

No se incluyen en el repo, para no filtrar credenciales ni datos personales:

- `~/.config/opencode/service.json` (contraseña de servicio)
- `~/.config/zen/*/logins.json`, `cookies.sqlite`, `key4.db`, `prefs.js`
- `~/.local/share/keyrings`, `~/.local/share/bennu/localsend-identity.pem`
- `~/.config/antigravity/credential-user-scope`, `~/.config/kilo`, `~/.config/walksylib`
- `~/.zsh_history`, `~/.bash_history`, `~/.python_history`, `~/.zcompdump`,
  `~/.Xauthority`, `~/.config/dconf/user` (binario; se exporta con `dconf dump`)
- Cachés (`~/.cache`, `~/.npm/_cacache`, `~/.local/share/nvim/lazy`, `~/.rustup`,
  `~/.cargo/registry`, `~/.t3`, `~/.var`, `Projects`, descargas, música, etc.)
- El resto de wallpapers personales (solo se incluyen los dos activos)
- Datos de Bluetooth recientes y dirección MAC de `dconf`
- Correo personal de `~/.gitconfig` (se parametriza con `%GIT_EMAIL%`)

Si quieres restaurar tus contraseñas/perfiles del navegador, cópialos a mano
desde una copia privada fuera del repo.

---

## 5. Notas de hardware / solución de problemas

- **Audio silencioso tras clonar**: el códec SOF ES8336 puede necesitar guardar
  el estado de ALSA una vez calibrado: `wpctl set-volume @DEFAULT_AUDIO_SINK@ 50%`
  y luego `sudo alsactl store` (el servicio runit `alsa` lo restaurará en cada
  arranque). Comprueba `sudo dmesg | grep sof` si no aparece el dispositivo.
- **Brillo**: `brightnessctl -d intel_backlight s 50%` se aplica en el autostart
  de Mango.
- **Weylus**: requiere grupo `uinput` + regla udev + puertos 1701/9001 en UFW.
  Si estás por SSH, `install.sh` añade las reglas pero **no activa UFW** para
  no cortar la conexión.
- **`.xinitrc` / `.xprofile`**: restos de una configuración X11 anterior (dwm),
  no se usan en la sesión Wayland Mango.
- **`~/.config/hypr`**: configuración anterior de Hyprland, conservada por
  completo por si quieres volver a usarla.
- **Tema SDDM `silent`**: no viene en los repos de Artix; se instala desde
  `usr/share/sddm/themes/silent`.
