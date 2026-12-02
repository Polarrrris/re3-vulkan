## Notes

Thanks to halpz and the [re3](https://github.com/halpz/re3) project, [Nosro1](https://github.com/nosro1/re3) for porting it, and Orson for the original PortMaster port.

The Vulkan renderer is [librw-vulkan](https://github.com/Polarrrris/librw-vulkan). On devices with a Vulkan driver the game uses it (`re3_vk`), otherwise it falls back to OpenGL ES (`re3`). On the R36S it runs at 60 fps instead of about 23. The first launch is slower while shaders and textures are cached in `ports/gta3/vkcache`.

## Installation

Copy all files from the original game into `ports/gta3/`.

The game requires assets from the classic version released in 2002 (not the Definitive Edition, 2021).
Versions from Steam (no longer available to buy) and Rockstar Store are confirmed to work fine.

If needed, readjust analog sticks sensitivity/deadzone by changing
[Left,Right]StickSens[X,Y] or [Left,Right]StickDeadzone values in re3.ini.
