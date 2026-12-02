#!/bin/bash
# Built from https://github.com/nosro1/re3 (branch sdl2)
# re3_vk: librw with a Vulkan renderer, https://github.com/Polarrrris/librw-vulkan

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

GAMEDIR="/$directory/ports/gta3"
cd "$GAMEDIR"

> "$GAMEDIR/log.txt" && exec > >(tee "$GAMEDIR/log.txt") 2>&1

if [ ! -d "$GAMEDIR/data" ]; then
  pm_message "Missing game files. Copy original game files to ports/gta3."
  sleep 5
  pm_finish
  exit 1
fi

# re3 files overwrite some of the game's, so they are installed after the game files
if [ -d "$GAMEDIR/re3-data" ]; then
  cp -rf "$GAMEDIR/re3-data"/* "$GAMEDIR" && rm -rf "$GAMEDIR/re3-data"
fi

chmod +x re3 re3_gl re3_vk
$ESUDO chmod 666 /dev/uinput
export SDL_GAMECONTROLLERCONFIG="$sdl_controllerconfig"

if glxinfo 2>/dev/null | grep -q "OpenGL version string"; then
  sed -i "/JoystickName/c\JoystickName = $(cat /sys/class/input/js0/device/name)" re3.ini
  $GPTOKEYB "re3_gl" &
  pm_platform_helper "$GAMEDIR/re3_gl"
  ./re3_gl
  pm_finish
  exit
fi

export LD_LIBRARY_PATH="$GAMEDIR/libs:$LD_LIBRARY_PATH"

# Vulkan: pace with vsync instead of re3's 30 fps limiter, which busy-waits
FL=$(sed -n 's/^FrameLimiter=//p' re3.ini)
VS=$(sed -n 's/^VSync=//p' re3.ini)
sed -i -e 's/^FrameLimiter=.*/FrameLimiter=0/' -e 's/^VSync=.*/VSync=1/' re3.ini

$GPTOKEYB "re3_vk" &
pm_platform_helper "$GAMEDIR/re3_vk"
START=$SECONDS
./re3_vk
# no usable Vulkan driver: re3_vk fails at startup, fall back to OpenGL ES
if [ $? -ne 0 ] && [ $((SECONDS - START)) -lt 10 ]; then
  pm_gptokeyb_finish
  sed -i -e "s/^FrameLimiter=.*/FrameLimiter=$FL/" -e "s/^VSync=.*/VSync=$VS/" re3.ini
  $GPTOKEYB "re3" &
  ./re3
fi

pm_finish
