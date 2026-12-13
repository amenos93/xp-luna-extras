#!/usr/bin/env python3
"""Fit XP's light-blue notification area to the widgets on your taskbar.

xp-luna-plasma paints the light-blue tray area into the taskbar background with a fixed width
(420 px). If you put more widgets next to the clock and system tray (CPU, memory, network
monitors, weather, ...), the first ones end up half on the dark-blue taskbar and half on the
light-blue tray, cut by the tray's edge. This tool measures where the first widget after the
task manager starts and repaints the tray area so its edge sits just before it, as in XP.

Run it again whenever you add, remove or resize widgets on the right side of the taskbar.

usage: fit-tray.py [--upstream XP_LUNA_PLASMA_DIR] [--gap PX]
"""
import argparse
import json
import os
import subprocess
import sys
from pathlib import Path

DATA = Path(os.environ.get("XDG_DATA_HOME", Path.home() / ".local/share"))
THEMES = DATA / "plasma/desktoptheme"
VARIANTS = {"blue": "BLUE", "olive": "HOMESTEAD", "silver": "METALLIC"}

# Plasma's scripting API: report every panel's task manager and the widgets to its right.
SCRIPT = r"""
var out = [];
for (const p of panels()) {
  const ws = p.widgets(); let tm = null;
  for (const w of ws) if (w.type.indexOf("taskmanager") >= 0) tm = w.geometry;
  if (!tm) continue;
  let first = 1e9;
  for (const w of ws) { const g = w.geometry; if (g.x >= tm.x + tm.width && g.width > 0) first = Math.min(first, g.x); }
  out.push({panel: p.id, location: p.location, height: p.height, tmEnd: tm.x + tm.width, first: first});
}
print(JSON.stringify(out));
"""


def qdbus():
    for q in ("qdbus6", "qdbus-qt6", "qdbus"):
        if subprocess.run(["sh", "-c", f"command -v {q}"], capture_output=True).returncode == 0:
            return q
    sys.exit("qdbus6 not found")


def screen_width():
    outs = json.loads(subprocess.run(["kscreen-doctor", "-j"], capture_output=True, timeout=10).stdout)["outputs"]
    o = sorted((o for o in outs if o.get("enabled")), key=lambda o: o.get("priority", 99))[0]
    mode = next(m for m in o["modes"] if m["id"] == o["currentModeId"])
    w = mode["size"]["width"]
    return round(w / o["scale"]) if o.get("scale") else w


def upstream_dir(arg):
    if arg:
        return Path(arg)
    state = DATA / "xp-luna-extras/state"
    if state.exists():
        for line in state.read_text().splitlines():
            if line.startswith("UPSTREAM="):
                return Path(line.split("=", 1)[1])
    sys.exit("give the xp-luna-plasma folder with --upstream")


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--upstream", help="xp-luna-plasma folder (default: the one install.sh used)")
    ap.add_argument("--gap", type=int, default=18, help="space between the tray edge and the first widget (px)")
    a = ap.parse_args()

    up = upstream_dir(a.upstream)
    if not (up / "luna_assets.py").exists() or not (up / "iso-extract/luna").is_dir():
        sys.exit(f"{up} is not a built xp-luna-plasma folder (run install.sh first)")

    res = subprocess.run([qdbus(), "org.kde.plasmashell", "/PlasmaShell", "org.kde.PlasmaShell.evaluateScript", SCRIPT],
                         capture_output=True, text=True)
    panels = json.loads(res.stdout.strip() or "[]")
    panels = [p for p in panels if p["first"] < 1e9]
    if not panels:
        sys.exit("no taskbar with widgets right of the task manager found")
    p = panels[0]
    W = screen_width()
    tray_w = W - p["first"] + a.gap
    print(f"screen {W}px, task manager ends at {p['tmEnd']:.0f}, first tray widget at {p['first']:.0f}: tray width {tray_w:.0f}px")

    sys.path.insert(0, str(up))
    import luna_assets  # noqa: E402  (xp-luna-plasma's own painter)

    done = 0
    for name, key in VARIANTS.items():
        theme = THEMES / f"xp-luna-{name}"
        if not (theme / "widgets").is_dir():
            continue
        luna_assets.VARIANT = key
        luna_assets.plasma_taskbar(theme, p["height"], int(round(tray_w)), W)
        done += 1
    if not done:
        sys.exit(f"no xp-luna desktop themes in {THEMES}")

    # drop Plasma's cached copy of the old background, then restart the shell to load the new one
    cache = Path(os.environ.get("XDG_CACHE_HOME", Path.home() / ".cache"))
    for f in cache.glob("plasma_theme_xp-luna-*.kcache"):
        f.unlink()
    subprocess.run(["sh", "-c", "rm -rf \"$0\"/ksvg-elements*", str(cache)])
    subprocess.Popen(["plasmashell", "--replace"], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL,
                     start_new_session=True)
    print("done: the taskbar reloads in a few seconds")


if __name__ == "__main__":
    main()
