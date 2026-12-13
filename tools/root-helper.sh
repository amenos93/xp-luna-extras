#!/bin/sh
# Root part of xp-luna-extras. Called by install.sh / uninstall.sh through sudo or pkexec.
#   root-helper.sh install [boot THEMEDIR] [login THEMEDIR CURSORDIR]
#   root-helper.sh uninstall [boot PREVTHEME] [login PREVDM]
# ROOT=/some/dir (testing only) installs under that prefix and skips systemctl / initramfs.
set -eu
ROOT="${ROOT:-}"
PLY="$ROOT/usr/share/plymouth/themes/xp-boot"
SDDM_THEME="$ROOT/usr/share/sddm/themes/xp-welcome"
SDDM_CONF="$ROOT/etc/sddm.conf.d/99-xp-welcome.conf"

regen_initramfs() {
  [ -n "$ROOT" ] && { echo "(test) would rebuild initramfs"; return; }
  echo "Rebuilding the initramfs so the boot screen is used ..."
  if command -v limine-mkinitcpio >/dev/null; then limine-mkinitcpio
  elif command -v mkinitcpio >/dev/null; then mkinitcpio -P
  elif command -v dracut >/dev/null; then dracut --regenerate-all -f
  elif command -v update-initramfs >/dev/null; then update-initramfs -u -k all
  else echo "Could not find an initramfs tool: rebuild your initramfs yourself." >&2; fi
}
set_plymouth() {
  [ -n "$ROOT" ] && { echo "(test) would set plymouth theme $1"; return; }
  plymouth-set-default-theme "$1"
}
dm() {  # dm enable|disable NAME
  [ -n "$ROOT" ] && { echo "(test) would systemctl $1 $2"; return; }
  systemctl "$1" "$2.service" 2>/dev/null || true
}

action="$1"; shift
while [ $# -gt 0 ]; do
  part="$1"; shift
  case "$action:$part" in
    install:boot)
      src="$1"; shift
      rm -rf "$PLY"; mkdir -p "$PLY"; cp "$src"/* "$PLY/"; chmod -R a+rX "$PLY"
      set_plymouth xp-boot
      regen_initramfs ;;
    install:login)
      src="$1" cursors="$2"; shift 2
      rm -rf "$SDDM_THEME"; mkdir -p "$SDDM_THEME"; cp -r "$src"/* "$SDDM_THEME/"; chmod -R a+rX "$SDDM_THEME"
      if [ -d "$cursors" ]; then rm -rf "$ROOT/usr/share/icons/xp-luna-cursors"; mkdir -p "$ROOT/usr/share/icons"
        cp -r "$cursors" "$ROOT/usr/share/icons/"; chmod -R a+rX "$ROOT/usr/share/icons/xp-luna-cursors"; fi
      mkdir -p "$(dirname "$SDDM_CONF")"
      printf '[Theme]\nCurrent=xp-welcome\nCursorTheme=xp-luna-cursors\n' > "$SDDM_CONF"
      cur="$(basename "$(readlink -f "$ROOT/etc/systemd/system/display-manager.service" 2>/dev/null)" .service)"
      if [ "$cur" != sddm ]; then
        [ -n "$cur" ] && [ "$cur" != display-manager ] && dm disable "$cur"
        dm enable sddm
      fi
      echo "Login screen installed (SDDM, theme xp-welcome)." ;;
    uninstall:boot)
      prev="$1"; shift
      rm -rf "$PLY"
      [ -n "$prev" ] && set_plymouth "$prev"
      regen_initramfs ;;
    uninstall:login)
      prev="$1"; shift
      rm -f "$SDDM_CONF"; rm -rf "$SDDM_THEME"
      if [ -n "$prev" ] && [ "$prev" != sddm ]; then dm disable sddm; dm enable "$prev"; fi
      echo "Login screen removed${prev:+ ($prev restored)}." ;;
    *) echo "root-helper: bad arguments" >&2; exit 2 ;;
  esac
done
