# Allview X4 Soul Infinity Z — Android/TWRP port

## Layout
- This repo (~/allview-port): device tree, notes, AGENTS.md, STATE.md. Text and small files only.
- Workbench (~/allviewproj): raw dumps, unpacked images, raw device info. NOT a repo, dumps are read-only. Never copy images or dumps into this repo.
- If you can't read the workbench, work from notes/ and ask the user to run commands that need the real images.

## Roles
- Codex: runs commands locally, edits files, builds, keeps STATE.md current.
- Claude (chat, no machine access): reviews, interprets pasted output, researches. Verify its claims before relying on them.
- User: the only one who flashes or boots the phone.

## Hard rules
- NEVER run flash/write commands (mtk w/wl/e, fastboot flash/erase, dd to /dev/block, GPT edits) without explicit user approval for that exact command.
- Never modify or commit anything from dump/ or dump_all/.
- Never commit serial numbers, IMEI, or nvram/nvdata/proinfo/protect* contents. Strip androidboot.serialno from any cmdline you save.
- Mark anything unverified as UNVERIFIED in STATE.md.

## Verified facts
- SoC MT6750T; kernel platform name mt6755 (fstab.mt6755, init.mt6755.rc)
- Stock Android 7.0 (NRD90M), build X4_Soul_Infinity_Z_SV10.0
- Kernel: Linux 3.18.35+, GCC 4.9 (matches AOSP aarch64-linux-android-4.9), built Oct 2017; arm64 kernel
- boot.img header v0, pagesize 2048, base 0x40000000, kernel_offset 0x80000, ramdisk_offset 0x5000000, second_offset 0xf00000, tags_offset 0x4000000, cmdline in image: bootopt=64S3,32N2,64N2 (LK appends the rest at boot)
- boot.img ramdisk is plain gzip (no MTK header); /proc/config.gz does not exist
- No vendor partition (blobs in /system/vendor); dm-verity on /system; /data force-encrypted (forceencrypt, key footer in metadata partition)
- fstab paths: /dev/block/platform/mtk-msdc.0/11230000.msdc0/by-name/<name>; para is /misc; SD card on msdc1 (11240000)
- Partition table: notes/partitiontable.txt (boot and recovery 16 MB; system 0xdb000000; cache 0x1b000000)
- Display 720x1440; backlight /sys/class/leds/lcd-backlight/brightness, max 255
- Bootloader unlocked; Magisk root working; BROM access via mtkclient works with no auth (SBC/SLA/DAA off)

## Unverified
- Userspace ABI (32 vs 64-bit): check ro.product.cpu.abilist and ro.zygote in default.prop
- Product name aeon6750_65_n (from the first draft README): confirm in build.prop
- recovery.img header values and kernel header (compare with boot.img)
- Recovery pixel format (RGBX_8888 is a guess; try RGBA_8888, BGRA_8888 if colors are wrong)
- Which TWRP branch builds cleanly (build in an Ubuntu 18.04 container)

## Current goal
TWRP first (prebuilt stock recovery kernel). Then decide: Treble/vendor partition or a full ROM port. Kernel source from Allview not yet found.

## Workflow
1. Read STATE.md first.
2. After each task, append to STATE.md: date, what was done, exact commands, results, open questions.
3. Commit with a short message. Check git status before committing.
