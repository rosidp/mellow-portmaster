#!/bin/bash
# Menjalankan Mellow dengan library bawaan port
D=$(cd "$(dirname "$0")" && pwd)
MUSIC="$1"
unset LD_PRELOAD LD_LIBRARY_PATH
L="$D/libs.aarch64"
run() { "$L/mellow-ld" --library-path "$L" "$@"; }

export HOME="$D/conf" XDG_CONFIG_HOME="$D/conf/config" XDG_CACHE_HOME="$D/conf/cache" XDG_DATA_HOME="$D/conf/data"
mkdir -p "$XDG_CONFIG_HOME" "$XDG_CACHE_HOME/fontconfig" "$XDG_DATA_HOME"
echo "XDG_MUSIC_DIR=\"$MUSIC\"" > "$XDG_CONFIG_HOME/user-dirs.dirs"

export XDG_DATA_DIRS="$D/share"
export GSETTINGS_SCHEMA_DIR="$D/share/glib-2.0/schemas" GSETTINGS_BACKEND=keyfile
export GST_PLUGIN_SYSTEM_PATH="$D/gst" GST_REGISTRY="$XDG_CACHE_HOME/gst.bin" GST_REGISTRY_FORK=no
export ALSA_CONFIG_DIR="$D/share/alsa" ALSA_CONFIG_PATH="$D/share/alsa/alsa.conf" ALSA_PLUGIN_DIR="$D/alsa-lib"
export LOCPATH="$D/share/locale-c" LANG=C.UTF-8 LC_ALL=C.UTF-8
export GIO_MODULE_DIR=/nonexistent GTK_A11Y=none
export GSK_RENDERER=cairo GDK_DISABLE=gl,vulkan
export GDK_DPI_SCALE="${GDK_DPI_SCALE:-1.25}"

cat > "$XDG_CACHE_HOME/fonts.conf" <<XML
<fontconfig><dir>$D/share/fonts</dir><cachedir>$XDG_CACHE_HOME/fontconfig</cachedir></fontconfig>
XML
export FONTCONFIG_FILE="$XDG_CACHE_HOME/fonts.conf"

# Bus D-Bus privat (GTK application membutuhkannya)
cat > "$XDG_CACHE_HOME/dbus.conf" <<XML
<busconfig><type>session</type><listen>unix:tmpdir=/tmp</listen><auth>EXTERNAL</auth>
<policy context="default"><allow send_destination="*"/><allow own="*"/><allow eavesdrop="true"/></policy></busconfig>
XML
{ read -r DBUS_SESSION_BUS_ADDRESS; read -r DBUS_PID; } < <(run "$D/bin/dbus-daemon" \
  --config-file="$XDG_CACHE_HOME/dbus.conf" --fork --print-address=1 --print-pid=1)
export DBUS_SESSION_BUS_ADDRESS

run "$D/bin/mellow"
kill "$DBUS_PID" 2>/dev/null
