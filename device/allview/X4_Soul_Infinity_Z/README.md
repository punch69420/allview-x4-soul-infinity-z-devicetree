# TWRP device tree: Allview X4 Soul Infinity Z

Target is based on the supplied stock Android 7 dump: product `aeon6750_65_n`,
platform `mt6755`, kernel 3.18.35, and 64-bit Android userspace. The recovery
kernel is copied from the supplied `dump/recovery.img`; it is a gzip kernel
payload and the image uses a 2048-byte page size.

## Build

Place this directory at `device/allview/X4_Soul_Infinity_Z` in the Omni-based
TWRP 9.0 source tree (with `vendor/omni/config/common.mk`), then run:

```sh
source build/envsetup.sh
lunch omni_X4_Soul_Infinity_Z-eng
mka recoveryimage
```

The boot image parameters were read from the supplied `dump/recovery.img`,
not `dump/boot.img`. This is a starting device tree, not a tested recovery
image. The stock fstab forces encryption on `/data`; this tree disables TWRP
crypto support, so encrypted data and internal storage will not be available
until data is formatted. Use external SD or ADB sideload initially.

The stock ramdisk references the `lcd-backlight` brightness node, but the live
sysfs range and pixel colors still need checking on the phone. The configured
RGBX format and 0–255 brightness range are initial MTK settings; adjust them if
the recovery display colors or brightness control are wrong. If your source
manifest and product naming are configured for Omni.
