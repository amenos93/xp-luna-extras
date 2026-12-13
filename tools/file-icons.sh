#!/usr/bin/env bash
# Builds the "xp-luna-extra" icon theme: Office-2003-style Word / Excel / PowerPoint icons and a
# books-style archive icon for every archive type (all drawn from scratch, see icons/*.svg), and
# XP's Notepad text icon for .sql files. Everything else comes from xp-luna (Inherits=xp-luna,...).
#
#   tools/file-icons.sh SVG_DIR ICONS_DIR      e.g. tools/file-icons.sh icons ~/.local/share/icons
set -euo pipefail
SVG="${1:?svg dir}"; ICONS="${2:?icons dir}"
OUT="$ICONS/xp-luna-extra"; BASE="$ICONS/xp-luna"
SIZES="16 22 24 32 48 64 96 128 256"

WORD="application-msword application-vnd.ms-word application-vnd.openxmlformats-officedocument.wordprocessingml.document
 application-vnd.openxmlformats-officedocument.wordprocessingml.template application-vnd.ms-word.document.macroenabled.12
 application-vnd.oasis.opendocument.text application-rtf text-rtf x-office-document"
EXCEL="application-vnd.ms-excel application-vnd.openxmlformats-officedocument.spreadsheetml.sheet
 application-vnd.openxmlformats-officedocument.spreadsheetml.template application-vnd.ms-excel.sheet.macroenabled.12
 application-vnd.oasis.opendocument.spreadsheet text-csv x-office-spreadsheet"
PPT="application-vnd.ms-powerpoint application-vnd.openxmlformats-officedocument.presentationml.presentation
 application-vnd.openxmlformats-officedocument.presentationml.slideshow application-vnd.oasis.opendocument.presentation
 x-office-presentation"
ARCHIVE="application-zip application-x-zip application-x-zip-compressed application-vnd.rar application-x-rar
 application-x-rar-compressed application-x-7z-compressed application-x-tar application-x-compressed-tar
 application-x-bzip-compressed-tar application-x-bzip2-compressed-tar application-x-xz-compressed-tar
 application-x-zstd-compressed-tar application-x-lzma-compressed-tar application-gzip application-x-gzip
 application-x-bzip application-x-bzip2 application-x-xz application-zstd application-x-lzma application-x-archive
 application-x-cpio application-x-arj application-x-lha application-x-cd-image application-x-iso9660-image
 package-x-generic"
SQL="application-sql text-x-sql"

rm -rf "$OUT"; mkdir -p "$OUT"
dirs=""; for s in $SIZES; do dirs="$dirs${dirs:+,}${s}x${s}"; done
{ printf '[Icon Theme]\nName=XP Luna Icons (extra)\nComment=XP Luna with Office, archive and SQL file icons\nInherits=xp-luna,breeze,hicolor\nDirectories=%s\n' "$dirs"
  for s in $SIZES; do printf '\n[%sx%s]\nSize=%s\nType=Fixed\nContext=MimeTypes\n' "$s" "$s" "$s"; done; } > "$OUT/index.theme"

for s in $SIZES; do
  d="$OUT/${s}x${s}"; mkdir -p "$d"
  [ "$s" -le 24 ] && v=-small || v=""
  for kind in word excel ppt rar; do
    f="$SVG/$kind$v.svg"; [ -f "$f" ] || f="$SVG/$kind.svg"   # rar has one drawing for all sizes
    rsvg-convert -w "$s" -h "$s" "$f" -o "$d/_$kind.png"
  done
  for n in $WORD; do ln -sf _word.png "$d/$n.png"; done
  for n in $EXCEL; do ln -sf _excel.png "$d/$n.png"; done
  for n in $PPT; do ln -sf _ppt.png "$d/$n.png"; done
  for n in $ARCHIVE; do ln -sf _rar.png "$d/$n.png"; done
  if [ -f "$BASE/${s}x${s}/text-plain.png" ]; then
    for n in $SQL; do cp "$BASE/${s}x${s}/text-plain.png" "$d/$n.png"; done
  fi
done
echo "  xp-luna-extra icon theme: $(find "$OUT" -name '*.png' | wc -l) icons"
