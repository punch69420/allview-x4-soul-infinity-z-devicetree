# TWRP device tree: Allview X4 Soul Infinity Z

Target is based on stock Android 7: product `aeon6750_65_n`, platform
`mt6755`, and kernel 3.18.35. Stock Android supports 64-bit userspace; this
recovery uses a 32-bit ARM userspace to fit the 16 MB recovery partition while
keeping the stock 64-bit recovery kernel. The kernel payload is copied from
the stock `recovery.img`; the boot image uses a 2048-byte page size.

## Build

Place this directory at `device/allview/X4_Soul_Infinity_Z` in the Omni-based
TWRP 9.0 source tree (with `vendor/omni/config/common.mk`), then run:

```sh
source build/envsetup.sh
lunch omni_X4_Soul_Infinity_Z-eng
mka recoveryimage
```

The boot image parameters were read from the stock `recovery.img`, not
`boot.img`. A recovery image builds, but the latest image has not been
boot-tested. TWRP crypto support is disabled, so encrypted `/data` and internal
storage will not be available until data is formatted. To fit the partition,
the build omits Python, Bash, Nano, MTP, NTFS, and exFAT support. Use a FAT
external SD card or ADB sideload initially.

The stock ramdisk references the `lcd-backlight` brightness node, but the live
sysfs range and pixel colors still need checking on the phone. The configured
RGBX format and 0–255 brightness range are initial MTK settings; adjust them
if the recovery display colors or brightness control are wrong.
