#!/usr/bin/env bash
# xp-luna-extras: a complete Windows XP look for KDE Plasma 6, from boot to shutdown.
#
#   ./install.sh --iso ~/winxp.iso              install everything
#   ./install.sh --iso ~/winxp.iso --layout     also replace your panels with the XP taskbar
#
# It installs xp-luna-plasma (themes, icons, cursors, sounds, Start menu) and adds:
#   boot screen + "Windows is shutting down..." screen (Plymouth), Welcome login screen (SDDM),
#   Welcome-style lock screen, yellow balloon notifications, Explorer's toolbar icons and
#   Office / archive / SQL file icons.
# All Windows artwork is taken from YOUR OWN Windows XP disc image; none is shipped here.
#
# Options
#   --iso PATH            Windows XP install disc image (needed)
#   --variant NAME        blue (default), olive or silver
#   --layout              replace the current panels with the XP taskbar + Start menu
#   --upstream DIR        use an existing xp-luna-plasma checkout instead of cloning it
#   --no-boot             skip the boot/shutdown screen      (needs root)
#   --no-login            skip the login screen              (needs root, switches to SDDM)
#   --no-lock             skip the lock screen
#   --no-notifications    skip the balloon notifications     (compiles a small Plasma plugin)
#   --no-file-icons       skip the Word/Excel/PowerPoint/archive/SQL file icons
#   -h, --help            show this help
set -euo pipefail

HERE="$(cd "$(dirname "$0")" && pwd)"
DATA="${XDG_DATA_HOME:-$HOME/.local/share}/xp-luna-extras"
CONF="${XDG_CONFIG_HOME:-$HOME/.config}"
UPSTREAM_URL="https://github.com/MegaManx3163/xp-luna-plasma"

ISO="" VARIANT=blue LAYOUT=0 UPSTREAM=""
BOOT=1 LOGIN=1 LOCK=1 NOTIF=1 FILEICONS=1
while [ $# -gt 0 ]; do
  case "$1" in
    --iso) ISO="${2:?--iso needs a path}"; shift 2 ;;
    --variant) VARIANT="${2:?}"; shift 2 ;;
    --layout) LAYOUT=1; shift ;;
    --upstream) UPSTREAM="${2:?}"; shift 2 ;;
    --no-boot) BOOT=0; shift ;;
    --no-login) LOGIN=0; shift ;;
    --no-lock) LOCK=0; shift ;;
    --no-notifications) NOTIF=0; shift ;;
    --no-file-icons) FILEICONS=0; shift ;;
    -h|--help) sed -n '2,25p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
    *) echo "unknown option: $1 (see --help)" >&2; exit 1 ;;
  esac
done
case "$VARIANT" in blue|olive|silver) ;; *) echo "--variant must be blue, olive or silver" >&2; exit 1 ;; esac
[ -n "$ISO" ] || { echo "Give your Windows XP disc image: ./install.sh --iso /path/to/winxp.iso" >&2; exit 1; }
[ -f "$ISO" ] || { echo "ISO not found: $ISO" >&2; exit 1; }
ISO="$(readlink -f "$ISO")"

say() { printf '\n\033[1;34m==>\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33mwarning:\033[0m %s\n' "$*" >&2; }

# ------------------------------------------------------------------ requirements
missing=()
need() { command -v "$1" >/dev/null 2>&1 || missing+=("$2"); }
need git git
need python3 python3
python3 -c 'import PIL' 2>/dev/null || missing+=("python-pillow")
need curl curl
command -v 7z >/dev/null || command -v 7zz >/dev/null || missing+=("7zip")
need cabextract cabextract
need wrestool icoutils
if [ "$NOTIF" = 1 ]; then need cmake cmake; need ninja ninja; need patch patch
  [ -d /usr/share/ECM ] || missing+=("extra-cmake-modules"); fi
[ "$BOOT" = 1 ] && need plymouth-set-default-theme plymouth
[ "$LOGIN" = 1 ] && need sddm sddm
if [ ${#missing[@]} -gt 0 ]; then
  echo "Missing: ${missing[*]}" >&2
  echo "On Arch/CachyOS: sudo pacman -S --needed git python-pillow python-pyqt6 kvantum curl 7zip cabextract icoutils librsvg xorg-xcursorgen fontconfig cmake ninja patch extra-cmake-modules plymouth sddm" >&2
  echo "(or leave out a part with --no-boot / --no-login / --no-notifications)" >&2
  exit 1
fi
PLASMA_VER="$(QT_QPA_PLATFORM=offscreen plasmashell --version 2>/dev/null | awk '{print $2}')"
case "$PLASMA_VER" in 6.*) ;; *) echo "KDE Plasma 6 is required (found: ${PLASMA_VER:-none})" >&2; exit 1 ;; esac

# root commands: sudo in a terminal, otherwise a graphical password prompt
if [ "$(id -u)" = 0 ]; then echo "Run as your normal user, not root." >&2; exit 1; fi
asroot() { if [ -t 0 ] && command -v sudo >/dev/null; then sudo "$@"; else pkexec "$@"; fi; }

mkdir -p "$DATA"
STATE="$DATA/state"; touch "$STATE"
setstate() { grep -v "^$1=" "$STATE" > "$STATE.tmp" || true; echo "$1=$2" >> "$STATE.tmp"; mv "$STATE.tmp" "$STATE"; }

# ------------------------------------------------------------------ 1. xp-luna-plasma (+ our fixes)
if [ -z "$UPSTREAM" ]; then
  UPSTREAM="$DATA/xp-luna-plasma"
  if [ ! -d "$UPSTREAM/.git" ]; then
    say "Downloading xp-luna-plasma"
    git clone -q "$UPSTREAM_URL" "$UPSTREAM"
  fi
  git -C "$UPSTREAM" checkout -q -f "$(cat "$HERE/upstream/COMMIT")"
fi
say "Applying fixes to xp-luna-plasma"
for p in "$HERE"/upstream/*.patch; do
  if git -C "$UPSTREAM" apply --reverse --check "$p" 2>/dev/null; then echo "  already applied: $(basename "$p")"
  else git -C "$UPSTREAM" apply "$p" && echo "  applied: $(basename "$p")"; fi
done
setstate UPSTREAM "$UPSTREAM"

say "Installing xp-luna-plasma (this takes a few minutes)"
args=(--iso "$ISO" --apply "$VARIANT"); [ "$LAYOUT" = 1 ] && args+=(--layout)
(cd "$UPSTREAM" && ./install.sh "${args[@]}")

say "Building artwork from your XP disc"
python3 -I "$HERE/tools/build_assets.py" --iso "$ISO" --upstream "$UPSTREAM" --out "$DATA/assets"

# ------------------------------------------------------------------ Explorer toolbar icons
say "Folder window toolbar icons (Back, Forward, Up, Views, ...)"
ICONS="${XDG_DATA_HOME:-$HOME/.local/share}/icons/xp-luna"
touch "$DATA/toolbar-icons.list"     # every icon we ever added, for uninstall.sh
for d in "$DATA"/assets/toolbar-icons/*/; do
  s="$(basename "$d")"; mkdir -p "$ICONS/$s"
  for f in "$d"*.png; do      # only add what xp-luna-plasma doesn't have: never replace its icons
    n="$s/$(basename "$f")"
    if grep -qxF "$n" "$DATA/toolbar-icons.list"; then cp "$f" "$ICONS/$n"
    elif [ ! -e "$ICONS/$n" ]; then cp "$f" "$ICONS/$n"; echo "$n" >> "$DATA/toolbar-icons.list"; fi
  done
done
rm -f "${XDG_CACHE_HOME:-$HOME/.cache}"/icon-cache.kcache
echo "  $(wc -l < "$DATA/toolbar-icons.list") icons added"

# ------------------------------------------------------------------ Office / archive / SQL file icons
if [ "$FILEICONS" = 1 ]; then
  say "File icons (Word, Excel, PowerPoint, archives, SQL)"
  bash "$HERE/tools/file-icons.sh" "$HERE/icons" "${XDG_DATA_HOME:-$HOME/.local/share}/icons"
  kwriteconfig6 --notify --file kdeglobals --group Icons --key Theme xp-luna-extra
fi

# ------------------------------------------------------------------ 2. lock screen
if [ "$LOCK" = 1 ]; then
  say "Lock screen"
  rm -rf "$DATA/lockscreen"; mkdir -p "$DATA/lockscreen"
  cp "$HERE/lockscreen/LockScreen.qml" "$DATA/lockscreen/"
  cp -r "$DATA/assets/welcome-images" "$DATA/lockscreen/images"
  mkdir -p "$CONF/plasma-workspace/env"
  install -m 755 "$HERE/lockscreen/xp-luna-extras-lock.sh" "$CONF/plasma-workspace/env/"
  sh "$CONF/plasma-workspace/env/xp-luna-extras-lock.sh"
  echo "  done (active after the next login; try it now with: /usr/lib/kscreenlocker_greet --testing)"
fi

# ------------------------------------------------------------------ 3. balloon notifications
if [ "$NOTIF" = 1 ]; then
  say "Balloon notifications (building for Plasma $PLASMA_VER)"
  if "$HERE/notifications/build.sh" "$PLASMA_VER" "$DATA/notifications"; then
    for t in "${XDG_DATA_HOME:-$HOME/.local/share}"/plasma/desktoptheme/xp-luna-*; do
      [ -d "$t" ] || continue
      for d in "$t/dialogs" "$t/opaque/dialogs"; do mkdir -p "$d"; cp "$HERE/notifications/xpballoon.svg" "$d/"; done
    done
    mkdir -p "$CONF/plasma-workspace/env"
    install -m 755 "$HERE/notifications/xp-luna-extras-notifications.sh" "$CONF/plasma-workspace/env/"
    echo "  done (active after the next login)"
  else
    warn "the notification patch does not fit Plasma $PLASMA_VER yet; keeping Plasma's own notifications"
  fi
fi

# ------------------------------------------------------------------ 4. boot + shutdown screen, login screen (root)
ROOTARGS=()
if [ "$BOOT" = 1 ]; then
  prev="$(plymouth-set-default-theme 2>/dev/null || true)"
  [ "$prev" = xp-boot ] || [ -z "$prev" ] || grep -q '^PLYMOUTH_PREV=' "$STATE" || setstate PLYMOUTH_PREV "$prev"
  rm -rf "$DATA/xp-boot"; mkdir -p "$DATA/xp-boot"
  cp "$HERE"/plymouth/xp-boot.{plymouth,script} "$DATA"/assets/plymouth/*.png "$DATA/xp-boot/"
  ROOTARGS+=(boot "$DATA/xp-boot")
  grep -qw splash /proc/cmdline || warn "your kernel command line has no 'splash': add 'quiet splash' to your bootloader to see the boot screen (see docs/GUIDE.md)"
  if [ -f /etc/mkinitcpio.conf ] && ! cat /etc/mkinitcpio.conf /etc/mkinitcpio.conf.d/*.conf 2>/dev/null | grep -E '^\s*HOOKS' | grep -qw plymouth; then
    warn "the 'plymouth' hook is not in HOOKS in /etc/mkinitcpio.conf, so no boot screen will show: add it after 'systemd' (or 'udev') and run ./install.sh again (see docs/GUIDE.md)"
  fi
fi
if [ "$LOGIN" = 1 ]; then
  prev="$(basename "$(readlink -f /etc/systemd/system/display-manager.service 2>/dev/null)" .service)"
  [ "$prev" = sddm ] || [ -z "$prev" ] || [ "$prev" = display-manager ] || grep -q '^DM_PREV=' "$STATE" || setstate DM_PREV "$prev"
  rm -rf "$DATA/xp-welcome"; mkdir -p "$DATA/xp-welcome"
  cp "$HERE"/sddm/* "$DATA/xp-welcome/"
  cp -r "$DATA/assets/welcome-images" "$DATA/xp-welcome/images"
  cp -r "$DATA/assets/fonts" "$DATA/xp-welcome/fonts"
  cursors="${XDG_DATA_HOME:-$HOME/.local/share}/icons/xp-luna-cursors"; [ -d "$cursors" ] || cursors="$HOME/.icons/xp-luna-cursors"
  ROOTARGS+=(login "$DATA/xp-welcome" "$cursors")
fi
if [ ${#ROOTARGS[@]} -gt 0 ]; then
  say "System parts (boot screen / login screen): asking for your password"
  asroot "$HERE/tools/root-helper.sh" install "${ROOTARGS[@]}"
fi

# ------------------------------------------------------------------ 5. fit the tray area to the taskbar widgets
if [ -n "${WAYLAND_DISPLAY:-}${DISPLAY:-}" ]; then
  say "Fitting the light-blue tray area to your taskbar widgets"
  sleep 3   # let Plasma finish laying out the new taskbar
  python3 -I "$HERE/tools/fit-tray.py" --upstream "$UPSTREAM" || warn "could not fit the tray area; run tools/fit-tray.py after logging in again"
fi

say "Finished!"
echo "Log out and back in to see everything. The boot, shutdown and login screens appear on the next restart."
echo "Added or removed widgets next to the clock? Run $HERE/tools/fit-tray.py to fit the light-blue tray area again."
echo "To remove: $HERE/uninstall.sh"
