#!/bin/sh
# xp-luna-extras: Windows XP Welcome-style lock screen.
# Plasma's lock screen is part of the desktop *shell* package. This builds a user overlay of that
# package in which only the lock screen is replaced; everything else is a symlink to the system
# package, so Plasma updates keep working. Runs at every login (plasma-workspace/env).
# Plasma *sources* this file: no "exit" here.
SYS=/usr/share/plasma/shells/org.kde.plasma.desktop
SRC="${XDG_DATA_HOME:-$HOME/.local/share}/xp-luna-extras/lockscreen"
OV="${XDG_DATA_HOME:-$HOME/.local/share}/plasma/shells/org.kde.plasma.desktop"
rm -rf "$OV.tmp"
if [ -d "$SYS/contents" ] && [ -f "$SRC/LockScreen.qml" ] && mkdir -p "$OV.tmp/contents/lockscreen"; then
  ln -s "$SYS/metadata.json" "$OV.tmp/metadata.json"
  for f in "$SYS"/*; do n=$(basename "$f"); [ "$n" = contents ] || [ "$n" = metadata.json ] || ln -s "$f" "$OV.tmp/$n"; done
  for f in "$SYS"/contents/*; do n=$(basename "$f"); [ "$n" = lockscreen ] || ln -s "$f" "$OV.tmp/contents/$n"; done
  # keep the System Settings lock-screen page working
  for f in config.qml config.xml; do [ -e "$SYS/contents/lockscreen/$f" ] && ln -s "$SYS/contents/lockscreen/$f" "$OV.tmp/contents/lockscreen/$f"; done
  cp -r "$SRC/LockScreen.qml" "$SRC/images" "$OV.tmp/contents/lockscreen/"
  rm -rf "$OV" && mv "$OV.tmp" "$OV"
fi
unset SYS SRC OV f n
