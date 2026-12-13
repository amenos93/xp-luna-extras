#!/usr/bin/env bash
# Remove xp-luna-extras and give you back your previous look.
#
#   ./uninstall.sh                 remove everything (also runs xp-luna-plasma's uninstall)
#   ./uninstall.sh --keep-theme    remove only the extras, keep the XP Luna desktop theme
set -uo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
DATA="${XDG_DATA_HOME:-$HOME/.local/share}/xp-luna-extras"
CONF="${XDG_CONFIG_HOME:-$HOME/.config}"
KEEP=0
case "${1:-}" in --keep-theme) KEEP=1 ;; -h|--help) sed -n '2,5p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;; "") ;; *) echo "unknown option: $1" >&2; exit 1 ;; esac
[ -f "$DATA/state" ] || { echo "xp-luna-extras is not installed (no $DATA/state)." >&2; exit 1; }
get() { sed -n "s/^$1=//p" "$DATA/state" | tail -1; }
asroot() { if [ -t 0 ] && command -v sudo >/dev/null; then sudo "$@"; else pkexec "$@"; fi; }

echo "Removing lock screen, balloon notifications, toolbar and file icons ..."
rm -f "$CONF/plasma-workspace/env/xp-luna-extras-lock.sh" "$CONF/plasma-workspace/env/xp-luna-extras-notifications.sh"
rm -rf "${XDG_DATA_HOME:-$HOME/.local/share}/plasma/shells/org.kde.plasma.desktop"
rm -f "${XDG_DATA_HOME:-$HOME/.local/share}"/plasma/desktoptheme/xp-luna-*/{,opaque/}dialogs/xpballoon.svg

if [ -f "$DATA/toolbar-icons.list" ]; then
  while read -r n; do rm -f "${XDG_DATA_HOME:-$HOME/.local/share}/icons/xp-luna/$n"; done < "$DATA/toolbar-icons.list"
fi
ICONS="${XDG_DATA_HOME:-$HOME/.local/share}/icons"
if [ "$(kreadconfig6 --file kdeglobals --group Icons --key Theme 2>/dev/null)" = xp-luna-extra ]; then
  if [ -d "$ICONS/xp-luna" ]; then t=xp-luna; else t=breeze; fi
  kwriteconfig6 --notify --file kdeglobals --group Icons --key Theme "$t"
fi
rm -rf "$ICONS/xp-luna-extra"

ROOTARGS=()
[ -d /usr/share/plymouth/themes/xp-boot ] && ROOTARGS+=(boot "$(get PLYMOUTH_PREV)")
[ -d /usr/share/sddm/themes/xp-welcome ] && ROOTARGS+=(login "$(get DM_PREV)")
if [ ${#ROOTARGS[@]} -gt 0 ]; then
  echo "Removing boot and login screens (asks for your password) ..."
  asroot "$HERE/tools/root-helper.sh" uninstall "${ROOTARGS[@]}"
fi

UP="$(get UPSTREAM)"
if [ "$KEEP" = 0 ] && [ -x "$UP/uninstall.sh" ]; then
  echo "Removing the XP Luna desktop theme ..."
  (cd "$UP" && ./uninstall.sh)
fi
[ "$KEEP" = 0 ] && rm -rf "$DATA"
echo "Done. Log out and back in."
