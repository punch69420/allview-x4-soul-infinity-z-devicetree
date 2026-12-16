# device tree for the Allview X4 Soul Infinity Z

### what is here?
config files and a dockerfile for a compiling environment so that it won't break your system

### what works?
- it boots
- display (framebuffer)
- user interaction (touchscreen and buttons) -> only when booting with ``fastboot boot recovery.img``

### what doesn't work?
- physical buttons (something goes wrong when creating /dev/input/eventX [0-6])
- touchscreen (Goodix driver fails to bind in recovery mode: throws ``zxm boot in recovery mode!!!``)
- mounting partitions (...so no wiping or any partition related operation)

## how can you contribute?
kernel source from Allview themselves or a phone very related to it

patching the kernel image (in ``device > prebuilt > kernel``)
