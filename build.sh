#!/bin/bash
# Run inside an aarch64 Fedora 45 container (GTK 4.24, libadwaita 1.10, GStreamer 1.28)
set -euo pipefail
MELLOW_REV=ebc17ed4b6a95c18cac38ab0417f9d4f3bbf4d4b
[ "$(uname -m)" = aarch64 ] || { echo "Build harus di aarch64"; exit 1; }
ROOT=$(cd "$(dirname "$0")" && pwd)

dnf -y install git gcc meson cargo rust zip findutils pkgconf-pkg-config \
  gtk4-devel libadwaita-devel gstreamer1-devel glib2-devel dbus-daemon \
  gstreamer1-plugins-base gstreamer1-plugins-good gstreamer1-plugins-bad-free \
  gstreamer1-plugin-libav adwaita-icon-theme hicolor-icon-theme \
  adwaita-sans-fonts google-noto-sans-cjk-vf-fonts glibc-common

WORK=$(mktemp -d)
git clone https://github.com/Userwithaname/mellow "$WORK/src"
git -C "$WORK/src" checkout "$MELLOW_REV"
meson setup "$WORK/build" "$WORK/src" --prefix=/usr
DESTDIR="$WORK/dest" meson install -C "$WORK/build" --no-rebuild 2>/dev/null \
  || DESTDIR="$WORK/dest" meson install -C "$WORK/build"

OUT="$WORK/pkg"; G="$OUT/mellow"
mkdir -p "$OUT"; cp -r "$ROOT/port/." "$OUT/"
L="$G/libs.aarch64"; S="$G/share"
mkdir -p "$L" "$G/bin" "$G/gst" "$S/glib-2.0/schemas" "$S/icons" "$S/fonts" "$S/locale-c" "$G/licenses"

cp "$WORK/dest/usr/bin/mellow" "$G/bin/"
cp /usr/bin/dbus-daemon "$G/bin/"
cp "$WORK/src/LICENSE"* "$G/licenses/" 2>/dev/null || true

for p in coreelements playback typefindfunctions audioconvert audioresample volume \
         autodetect alsa pulseaudio audioparsers id3demux apetag flac mpg123 ogg vorbis \
         opus opusparse isomp4 wavparse aiff matroska replaygain libav app gio; do
  f=/usr/lib64/gstreamer-1.0/libgst$p.so
  if [ -f "$f" ]; then cp "$f" "$G/gst/"; else echo "WARN: plugin $p tidak ada"; fi
done

# Semua shared library yang dibutuhkan, termasuk glibc (CFW lama punya glibc tua)
for f in "$G/bin/"* "$G/gst/"*.so; do ldd "$f"; done \
  | awk '/=> \//{print $3}' | sort -u | while read -r lib; do cp -L "$lib" "$L/"; done
cp -L /lib/ld-linux-aarch64.so.1 "$L/mellow-ld"
cp -L /usr/lib64/libasound.so.2 "$L/"
cp -r /usr/lib64/alsa-lib "$G/alsa-lib" 2>/dev/null || true
cp -r /usr/share/alsa "$S/alsa"

cp /usr/share/glib-2.0/schemas/org.gtk.*.xml "$S/glib-2.0/schemas/"
cp "$WORK/dest/usr/share/glib-2.0/schemas/"*.gschema.xml "$S/glib-2.0/schemas/"
glib-compile-schemas "$S/glib-2.0/schemas"

cp -r /usr/share/icons/Adwaita /usr/share/icons/hicolor "$S/icons/"
cp -r "$WORK/dest/usr/share/icons/hicolor/." "$S/icons/hicolor/"
find /usr/share/fonts \( -path '*adwaita*' -o -name 'NotoSansCJK*' \) -type f -exec cp {} "$S/fonts/" \;
cp -r /usr/lib/locale/C.utf8 "$S/locale-c/" 2>/dev/null || true

# Cek dependensi lengkap
"$L/mellow-ld" --library-path "$L" --list "$G/bin/mellow" | tee "$WORK/deps"
! grep -q 'not found' "$WORK/deps"

(cd "$OUT" && zip -qr9 "$ROOT/mellow.zip" .)
ls -lh "$ROOT/mellow.zip"
