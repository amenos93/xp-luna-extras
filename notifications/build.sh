#!/bin/sh
# Build the patched Plasma notification applet (XP balloons) for a given Plasma version.
#   build.sh PLASMA_VERSION OUT_DIR
# Downloads only applets/notifications of plasma-workspace at that version from invent.kde.org,
# applies xp-balloon.patch and installs the plugin into OUT_DIR/qtplugins.
set -eu
V="$1" OUT="$2"
HERE="$(cd "$(dirname "$0")" && pwd)"
W="$OUT/src"
rm -rf "$W"; mkdir -p "$W"
curl -fsSL --retry 3 -o "$W/src.tar.gz" \
  "https://invent.kde.org/plasma/plasma-workspace/-/archive/v$V/plasma-workspace-v$V.tar.gz?path=applets/notifications"
tar -xzf "$W/src.tar.gz" -C "$W"
mv "$W"/plasma-workspace-v"$V"-applets-notifications/applets/notifications "$W/notifications"
rm -rf "$W/src.tar.gz" "$W"/plasma-workspace-v"$V"-applets-notifications
patch -d "$W/notifications" -p1 -s --no-backup-if-mismatch < "$HERE/xp-balloon.patch"
cp "$HERE/CMakeLists.txt.in" "$W/CMakeLists.txt"
if ! { cmake -S "$W" -B "$W/build" -G Ninja -DCMAKE_BUILD_TYPE=Release -Wno-dev && ninja -C "$W/build"; } > "$OUT/build.log" 2>&1; then
  tail -30 "$OUT/build.log" >&2; echo "build failed, full log: $OUT/build.log" >&2; exit 1
fi
mkdir -p "$OUT/qtplugins/plasma/applets"
cp "$W/build/bin/plasma/applets/org.kde.plasma.notifications.so" "$OUT/qtplugins/plasma/applets/"
echo "$V" > "$OUT/plasma-version"
