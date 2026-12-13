#!/bin/sh
# xp-luna-extras: Windows XP balloon notifications.
# Loads the patched Plasma notification applet only if it was built for the Plasma version that is
# running now, so a Plasma upgrade falls back to the stock notifications safely (re-run install.sh).
# Plasma *sources* this file: no "exit" here.
_xple_d="${XDG_DATA_HOME:-$HOME/.local/share}/xp-luna-extras/notifications"
if [ -f "$_xple_d/qtplugins/plasma/applets/org.kde.plasma.notifications.so" ] &&
   [ "$(cat "$_xple_d/plasma-version" 2>/dev/null)" = "$(QT_QPA_PLATFORM=offscreen plasmashell --version 2>/dev/null | awk '{print $2}')" ]; then
  export QT_PLUGIN_PATH="$_xple_d/qtplugins${QT_PLUGIN_PATH:+:$QT_PLUGIN_PATH}"
fi
unset _xple_d
