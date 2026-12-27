#!/bin/bash
XDG_DATA_HOME=${XDG_DATA_HOME:-$HOME/.local/share}
if [ -d "/opt/system/Tools/PortMaster/" ]; then
  controlfolder="/opt/system/Tools/PortMaster"
elif [ -d "/opt/tools/PortMaster/" ]; then
  controlfolder="/opt/tools/PortMaster"
elif [ -d "$XDG_DATA_HOME/PortMaster/" ]; then
  controlfolder="$XDG_DATA_HOME/PortMaster"
else
  controlfolder="/roms/ports/PortMaster"
fi
source $controlfolder/control.txt
[ -f "${controlfolder}/mod_${CFW_NAME}.txt" ] && source "${controlfolder}/mod_${CFW_NAME}.txt"
get_controls

GAMEDIR="/$directory/ports/mellow"
cd "$GAMEDIR"
> "$GAMEDIR/log.txt" && exec > >(tee "$GAMEDIR/log.txt") 2>&1

$ESUDO chmod +x "$GAMEDIR/run.sh" "$GAMEDIR/bin/"* "$GAMEDIR/libs.aarch64/mellow-ld"
MUSIC="${MELLOW_MUSIC:-/$directory/music}"
mkdir -p "$MUSIC"

$GPTOKEYB "mellow-ld" -c "$GAMEDIR/mellow.gptk" &
pm_platform_helper "$GAMEDIR/libs.aarch64/mellow-ld"

if [ -n "$WAYLAND_DISPLAY" ]; then
  # CFW sudah punya Wayland (mis. ROCKNIX): jalankan langsung
  GDK_BACKEND=wayland "$GAMEDIR/run.sh" "$MUSIC"
else
  weston_dir=/tmp/weston
  weston_runtime="weston_pkg_0.2"
  if [ ! -f "$controlfolder/libs/${weston_runtime}.squashfs" ]; then
    $ESUDO $controlfolder/harbourmaster --quiet --no-check runtime_check "${weston_runtime}.squashfs"
  fi
  $ESUDO mkdir -p "$weston_dir"
  [[ "$PM_CAN_MOUNT" != "N" ]] && $ESUDO umount "$weston_dir" 2>/dev/null
  $ESUDO mount "$controlfolder/libs/${weston_runtime}.squashfs" "$weston_dir"

  # Mode "drm ... system": GTK digambar software (cairo), jadi butuh compositor asli
  $ESUDO env $weston_dir/westonwrap.sh drm gl kiosk system \
    GDK_BACKEND=x11 WAYLAND_DISPLAY= "$GAMEDIR/run.sh" "$MUSIC"

  $ESUDO $weston_dir/westonwrap.sh cleanup
  [[ "$PM_CAN_MOUNT" != "N" ]] && $ESUDO umount "$weston_dir"
fi
pm_finish
