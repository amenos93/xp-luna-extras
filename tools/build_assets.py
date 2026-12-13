#!/usr/bin/env python3
"""Build the artwork for xp-luna-extras from the user's own Windows XP disc.

No Microsoft artwork is shipped in this repository. Everything is produced here from:
  * the Windows XP ISO the user owns (boot screen bitmaps inside NTOSKRNL.EX_, Explorer's
    toolbar icons inside SHELL32.DL_), and
  * the build directory of xp-luna-plasma (which itself extracts its artwork from the same ISO).

usage: build_assets.py --iso XP.iso --upstream XP_LUNA_PLASMA_DIR --out OUT_DIR
"""
import argparse
import glob
import shutil
import struct
import subprocess
import sys
import tempfile
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

WELCOME_FROM_SDDM = ["bottomline", "chess", "divider", "glow", "go-hot", "go", "help-hot", "help",
                     "password", "topline", "turnoff-hot", "turnoff", "userframe", "userframe-sel",
                     "usersel", "xplogo"]
WELCOME_FROM_STARTMENU = ["turnoff-bg", "turnoff-flag", "to-off-0", "to-off-1", "to-off-2",
                          "to-restart-0", "to-restart-1", "to-restart-2", "to-standby-0",
                          "to-standby-1", "to-standby-2", "cancel-0", "cancel-1", "cancel-2"]
FONTS = ["tahoma.ttf", "tahomabd.ttf", "framd.ttf"]


def run(*cmd, cwd=None):
    subprocess.run(cmd, cwd=cwd, check=True, stdout=subprocess.DEVNULL)


def extract(iso: Path, work: Path, name: str) -> Path:
    """Extract one compressed system file (e.g. NTOSKRNL.EX_) from a 32-bit or x64 XP disc."""
    seven = shutil.which("7z") or shutil.which("7zz") or "7z"
    packed = name[:-1] + "_"                       # NTOSKRNL.EXE -> NTOSKRNL.EX_
    for arch in ("I386", "AMD64"):
        subprocess.run([seven, "e", "-y", str(iso), f"{arch}/{packed}"], cwd=work,
                       stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        if (work / packed).exists():
            break
    else:
        sys.exit(f"{packed} not found on the disc: is this a Windows XP install disc?")
    run("cabextract", "-q", packed, cwd=work)
    return work / name.lower()


def bitmaps(dll: Path, work: Path) -> Path:
    out = work / (dll.name + ".bmp")
    out.mkdir()
    run("wrestool", "-x", "-t", "2", "-o", str(out) + "/", str(dll))
    return out


def boot_bitmaps(iso: Path, work: Path) -> Path:
    """The bitmap resources of ntoskrnl.exe: the XP boot screen."""
    return bitmaps(extract(iso, work, "NTOSKRNL.EXE"), work)


def load_bmp32(path: Path) -> Image.Image:
    """Read a 32-bit BMP keeping its alpha channel (Pillow drops it for BI_RGB bitmaps)."""
    d = path.read_bytes()
    off = struct.unpack_from("<I", d, 10)[0]
    w, h, _planes, bpp = struct.unpack_from("<iiHH", d, 18)
    if bpp != 32:
        return Image.open(path).convert("RGBA")
    raw = Image.frombuffer("RGBA", (w, abs(h)), d[off:off + w * abs(h) * 4], "raw", "BGRA", 0, -1 if h > 0 else 1)
    if raw.getextrema()[3][1] == 0:           # no alpha at all: opaque bitmap
        raw.putalpha(255)
    return raw.copy()


# Explorer's toolbar icons (shell32.dll bitmaps 214 = 24 px, 216 = 16 px; 215/217 are the "hot"
# versions): strip index -> freedesktop icon names used by Dolphin and other KDE apps.
TOOLBAR = {
    0: ["go-previous"], 1: ["go-next"], 28: ["go-up"], 2: ["bookmarks"], 3: ["bookmark-new"],
    5: ["edit-cut"], 6: ["edit-copy"], 7: ["edit-paste"], 8: ["edit-undo"], 9: ["edit-redo"],
    10: ["edit-delete"], 11: ["document-new"], 12: ["document-open"], 13: ["document-save"],
    14: ["document-print-preview"], 15: ["document-properties"], 16: ["help-contextual", "help-whatsthis"],
    17: ["edit-find", "system-search"], 19: ["document-print"], 4: ["view-split-left-right"],
    20: ["view-list-icons"], 21: ["view-list-details"], 23: ["view-list-tree", "view-list-text"],
    24: ["view-sort-ascending"], 29: ["network-connect"], 30: ["network-disconnect"], 31: ["folder-new"],
}


def toolbar_icons(iso: Path, work: Path, out: Path):
    bmp = bitmaps(extract(iso, work, "SHELL32.DLL"), work)
    strips = {24: load_bmp32(bmp / "shell32.dll_2_214.bmp"), 16: load_bmp32(bmp / "shell32.dll_2_216.bmp")}
    for size, src in ((16, 16), (22, 24), (24, 24)):
        d = out / f"{size}x{size}"
        d.mkdir(parents=True)
        strip = strips[src]
        for i, names in TOOLBAR.items():
            icon = strip.crop((i * src, 0, (i + 1) * src, src))
            if size != src:
                icon = icon.resize((size, size), Image.LANCZOS)
            for n in names:
                icon.save(d / f"{n}.png")


def plymouth(bmp: Path, out: Path):
    # The boot screen bitmaps are 4-bit; their real palette is bitmap 5's palette shifted by one.
    p5 = Image.open(bmp / "ntoskrnl.exe_2_5.bmp").getpalette()[:48]
    pal = p5[3:] + [255, 255, 255]
    pal += [0] * (768 - len(pal))

    def load(i):
        im = Image.open(bmp / f"ntoskrnl.exe_2_{i}.bmp")
        im.putpalette(pal)
        return im.convert("RGB")

    def up(im):  # 640x480 -> 1440x1080 (x2.25): nearest x9, then box /4
        w, h = im.size
        return im.resize((w * 9, h * 9), Image.NEAREST).resize((w * 9 // 4, h * 9 // 4), Image.BOX)

    bg, blocks = load(1), load(8)
    L, T, W, H = 257, 353, 122, 11           # progress bar slot in the 640x480 screen
    up(bg).save(out / "background.png")
    box = (578, 794, 851, 819)               # the same slot at x2.25
    for n, off in enumerate(range(0, W + 22, 8)):
        f = bg.copy()
        strip = Image.new("RGB", (W, H))
        strip.paste(blocks, (off - 22, 1))
        f.paste(strip, (L, T))
        up(f).crop(box).save(out / f"progress-{n}.png")


def shutdown_screen(images: Path, font: Path, out: Path, W=1920, H=1080):
    """XP's 'Windows is shutting down...' screen, drawn from the Welcome-screen parts."""
    s = min(W / 1024, H / 768)
    im = Image.new("RGB", (W, H), (0x5a, 0x7e, 0xdc))
    top, bot = int(78 * s), int(94 * s)
    glow = Image.open(images / "glow.png").convert("RGB").resize((int(219 * s * 1.6), int(207 * s * 1.6)), Image.LANCZOS)
    im.paste(glow, (0, top))
    d = ImageDraw.Draw(im)
    d.rectangle([0, 0, W, top], fill=(0, 0x30, 0x9c))
    d.rectangle([0, H - bot, W, H], fill=(0, 0x30, 0x9c))
    lt, lb = max(2, int(2 * s)), max(3, int(3 * s))
    im.paste(Image.open(images / "topline.png").convert("RGB").resize((W, lt)), (0, top - lt))
    im.paste(Image.open(images / "bottomline.png").convert("RGB").resize((W, lb)), (0, H - bot))
    lw, lh = int(137 * s * 1.15), int(86 * s * 1.15)
    logo = Image.open(images / "xplogo.png").convert("RGB").resize((lw, lh), Image.LANCZOS)
    fnt = ImageFont.truetype(str(font), int(15 * s * 1.25))
    text = "Windows is shutting down..."
    tw = d.textlength(text, font=fnt)
    block_h = lh + int(18 * s) + int(15 * s * 1.25)
    lx, ly = (W - lw) // 2, top + (H - bot - top - block_h) // 2
    im.paste(logo, (lx, ly))
    d.text((lx + lw - tw, ly + lh + int(18 * s)), text, font=fnt, fill="white")
    im.save(out / "shutdown.png")


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--iso", required=True, type=Path)
    ap.add_argument("--upstream", required=True, type=Path, help="xp-luna-plasma checkout, already built")
    ap.add_argument("--out", required=True, type=Path)
    a = ap.parse_args()

    build = a.upstream / "build"
    sddm_img = build / "sddm/xp-luna/images"
    menu_img = build / "plasma/plasmoids/org.local.xpstartmenu/contents/images/blue"
    fonts = build / "fonts/xp-luna"
    for p in (sddm_img, menu_img, fonts):
        if not p.is_dir():
            sys.exit(f"missing {p}: run xp-luna-plasma's install.sh --iso first")

    out = a.out
    shutil.rmtree(out, ignore_errors=True)
    welcome, ply, fnt = out / "welcome-images", out / "plymouth", out / "fonts"
    for p in (welcome, ply, fnt):
        p.mkdir(parents=True)

    for n in WELCOME_FROM_SDDM:
        shutil.copy(sddm_img / f"{n}.png", welcome)
    for n in WELCOME_FROM_STARTMENU:
        shutil.copy(menu_img / f"{n}.png", welcome)
    for f in FONTS:
        shutil.copy(fonts / f, fnt)

    with tempfile.TemporaryDirectory() as tmp:
        plymouth(boot_bitmaps(a.iso.resolve(), Path(tmp)), ply)
        toolbar_icons(a.iso.resolve(), Path(tmp), out / "toolbar-icons")
    shutdown_screen(welcome, fnt / "framd.ttf", ply)
    print(f"artwork built in {out}")


if __name__ == "__main__":
    main()
