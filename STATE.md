# State log

## 2026-12-16
- Done: full mtkclient dump (workbench); stock boot.img and recovery.img dumped; root restored with Magisk (patched stock boot.img).
- Done: ramdisk extracted; fstab.mt6755 read; backlight node and 720x1440 mode confirmed on device.
- Done: first draft of the TWRP device tree (device/allview/X4_Soul_Infinity_Z). Untested.
- To apply to the tree: single cmdline/offsets in BOARD_MKBOOTIMG_ARGS; partition sizes; TW_BRIGHTNESS_PATH and TW_MAX_BRIGHTNESS 255; screen 720x1440; recovery.fstab fixes (external_sd, nvdata, nvram); remove duplicate lines from device.mk.
- Open: unpack dump/recovery.img and compare its header with boot.img; check userspace ABI; pick TWRP branch; set up the build container.
- Blocker: no Allview kernel source yet. Plan: check Allview's site and GitHub, email Allview for GPL source, look at other MT6755 3.18 trees meanwhile.

## 2026-12-16 (later)
- Codex applied review fixes to the TWRP tree (single cmdline, offsets in MKBOOTIMG_ARGS, partition sizes from GPT, /external_sd, nvdata/nvram entries, removed duplicate fstab copy and twrp package line). Not built.
- Verified on device: backlight path /sys/class/leds/lcd-backlight/brightness, max 255, fb 720x1440.
- Still UNVERIFIED: pixel format; userspace ABI; whether prebuilt/kernel has an appended DTB; vendor/twrp vs vendor/omni.
- Next: build container (Ubuntu 18.04), sync minimal TWRP manifest, `mka recoveryimage`.

## 2026-12-16 (container setup)
- Build container defined in docker/Dockerfile (Ubuntu 18.04, OpenJDK 8, repo, ccache). Image tag: twrp-builder.
- Fixed Dockerfile: on 18.04 the packages are liblz4-tool (not lz4) and vim-common (for xxd). Rebuild status: UNVERIFIED (user rebuilding).
- Layout: TWRP source in ~/twrp-build (outside repo), ccache in ~/.ccache-twrp, device tree bind-mounted from ~/allview-port/device/allview to /src/device/allview.
- Git identity: mount host ~/.gitconfig read-only into the container (-v ~/.gitconfig:/home/builder/.gitconfig:ro); do git push from the host, not the container.
- Planned source: minimal TWRP manifest, branch twrp-9.0 (UNVERIFIED that it builds for this device).
- Next: docker build succeeds; repo init/sync; run `ls vendor/` to decide vendor/twrp vs vendor/omni; add device tree; lunch + mka recoveryimage.
- Open (unchanged): pixel format, userspace ABI, appended DTB in prebuilt/kernel.

## 2026-12-16 (ABI and build setup)
- Verified on device (user ran `adb shell getprop ro.product.cpu.abilist` and `adb shell getprop ro.zygote`): `arm64-v8a,armeabi-v7a,armeabi`; `zygote64_32`. Matches the 64-bit primary and 32-bit secondary ABI configuration.
- Build check: `docker images --format '{{.Repository}}:{{.Tag}}'` showed `twrp-builder:latest` and `ubuntu:18.04`; `/home/geo/twrp-build` was empty.
- Build not started: source initialization command `docker run --rm -v /tmp/twrp-build:/src twrp-builder repo init -u https://github.com/minimal-manifest-twrp/platform_manifest_twrp_aosp -b twrp-9.0 --depth=1` was interrupted by the user while they set up the build environment. Completion is unverified.
- Next: resume after the user finishes build environment setup; verify the TWRP source tree, then sync and run `mka recoveryimage`.

## 2026-12-16 (TWRP source sync)
- Disk check: `df -h /home` showed 171 GB available before sync.
- The supplied AOSP manifest command failed because `platform_manifest_twrp_aosp` has no `twrp-9.0` branch. Switched to the Omni manifest, which has that branch.
- Non-root Docker sync could not write to `/src` because the mounted build directories are root-owned. The source sync is running as container root; no host permission changes were made.
- Running command: `docker run --rm --user 0:0 -v /home/geo/twrp-build:/src -v /home/geo/.ccache-twrp:/ccache -v /home/geo/.gitconfig:/home/builder/.gitconfig:ro twrp-builder bash -lc 'repo init --depth=1 -u https://github.com/minimal-manifest-twrp/platform_manifest_twrp_omni.git -b twrp-9.0 && repo sync -c -j4 --no-tags --no-clone-bundle && ls vendor/'`.
- Result: `repo sync` finished successfully; `ls vendor/` returned `omni`. `df -h /home` showed 159 GB available during sync. There is no `vendor/twrp` in this source tree.
- Updated the device tree for Omni: `device.mk` inherits `vendor/omni/config/common.mk`; product makefile/product name/lunch choice changed to `omni_X4_Soul_Infinity_Z`.
- Build command: `docker run --rm -v /home/geo/twrp-build:/src -v /home/geo/.ccache-twrp:/ccache -v /home/geo/allview-port/device/allview:/src/device/allview -v /home/geo/.gitconfig:/home/builder/.gitconfig:ro twrp-builder bash -lc 'set -o pipefail; source build/envsetup.sh && lunch omni_X4_Soul_Infinity_Z-eng && mka recoveryimage 2>&1 | tee build.log'`.
- First build reached image packaging but failed because the 17,283,072-byte image exceeded the 16,777,216-byte recovery partition limit. Set `TW_EXCLUDE_BASH := true` and `TW_EXCLUDE_NANO := true` in BoardConfig; `mka installclean` was needed to remove their stale staged copies before rebuilding.
- Rebuild completed successfully with the same lunch target and `mka recoveryimage`; final image `/home/geo/twrp-build/out/target/product/X4_Soul_Infinity_Z/recovery.img` is 16,220,160 bytes (557,056 bytes under the partition limit). `file` reports Android bootimg, kernel address 0x40080000, ramdisk 0x45000000, page size 2048, cmdline `bootopt=64S3,32N2,64N2 buildvariant=eng`. SHA-256: `c0dda0ad3b86c736fe0a4b7c45ace85ee8bda91b5ffce4d20b612bfb8f882838`.
- Still unverified: recovery pixel format and all on-device behavior. The first image was subsequently flashed for a boot attempt; see below.

## 2026-12-16 (first recovery boot attempt)
- User reports flashing the built recovery image, selecting recovery with the key combo, seeing a black screen for about 2–10 seconds, then returning to Android without seeing TWRP.
- Checked locally: built `kernel` SHA-256 exactly matches `prebuilt/kernel` (`c9145b9f84934197eafb5c5d14f09f1f4676772af73b6d6dff009fd40dbcc4f0`). `file recovery.img` reports expected kernel/ramdisk addresses and 2048-byte page size.
- User supplied the previous boot log diagnosis: panic at `VFS: Unable to mount root fs on unknown-block(1,0)`, followed by the MTK watchdog reset. Local ramdisk inspection confirmed the first image had no root `/init`; its `init.rc` also requested `/sbin/recovery`, which was absent (the staged `teamwin` file was only the one-byte dummy module marker).
- Fixes: add `init` and `recovery` to `PRODUCT_PACKAGES`; build a 32-bit ARM recovery userspace while retaining `TARGET_KERNEL_ARCH := arm64`; exclude optional Python, Bash, Nano, MTP, NTFS, and exFAT support to fit the 16 MB partition.
- Rebuild command: `docker run --rm -v /home/geo/twrp-build:/src -v /home/geo/.ccache-twrp:/ccache -v /home/geo/allview-port/device/allview:/src/device/allview -v /home/geo/.gitconfig:/home/builder/.gitconfig:ro twrp-builder bash -lc 'set -o pipefail; source build/envsetup.sh && lunch omni_X4_Soul_Infinity_Z-eng && mka installclean && mka recoveryimage 2>&1 | tee -a build.log'`.
- After setting `TARGET_ARCH_VARIANT := armv8-a` to match the effective compiler target, final incremental command `docker run --rm -v /home/geo/twrp-build:/src -v /home/geo/.ccache-twrp:/ccache -v /home/geo/allview-port/device/allview:/src/device/allview -v /home/geo/.gitconfig:/home/builder/.gitconfig:ro twrp-builder bash -lc 'set -o pipefail; source build/envsetup.sh && lunch omni_X4_Soul_Infinity_Z-eng && mka recoveryimage 2>&1 | tee -a build.log'` succeeded.
- Final image `/home/geo/twrp-build/out/target/product/X4_Soul_Infinity_Z/recovery.img` is 16,592,896 bytes (184,320 bytes under the partition limit); SHA-256 `75ecf0d314937e48e935d790359e062784f86dbbb1454b2581f8fab57fe5e18c`. `file` reports Android bootimg with expected addresses and page size. Ramdisk gzip test passed and its cpio contains `/init`, `/init.rc`, and `/sbin/recovery`; both `init` and `recovery` are 32-bit ARM ELF files. Kernel hash still matches the stock recovery prebuilt.
- New image is not yet boot-tested. Pixel format and all device behavior remain UNVERIFIED.

## 2026-12-16 (second recovery boot diagnosis)
- User tested the corrected image and reported black screen followed by Android reboot. User copied `/sys/fs/pstore/console-ramoops` to host `/tmp/console-ramoops.txt` and grepped locally; the log shows PID 1 starts, then `init` logs `Couldn't open /sys/fs/selinux/null` and reboots to bootloader. The kernel no longer reports the earlier VFS panic.
- Initial hypothesis: the prior build's `ramdisk-recovery.cpio` lacked `/dev`, `/proc`, and `/sys`, while Android 9 `system/core/init/init.cpp` mounts tmpfs/proc/sysfs there before `InitKernelLogging()`. Since `system/core/init/log.cpp` reboots to bootloader when `/sys/fs/selinux/null` cannot be opened, these directories were added. This diagnosis was not confirmed as the root cause.
- Added small keep files under `device/allview/X4_Soul_Infinity_Z/recovery/root/{dev,proc,sys}` so the mountpoint directories are carried into the recovery ramdisk. Verified the rebuilt cpio now contains `dev`, `proc`, and `sys`.
- Build command: `docker run --rm -v /home/geo/twrp-build:/src -v /home/geo/.ccache-twrp:/ccache -v /home/geo/allview-port/device/allview:/src/device/allview -v /home/geo/.gitconfig:/home/builder/.gitconfig:ro twrp-builder bash -lc 'set -o pipefail; source build/envsetup.sh && lunch omni_X4_Soul_Infinity_Z-eng && mka recoveryimage 2>&1 | tee -a build.log'`.
- Build succeeded. Image: `/home/geo/twrp-build/out/target/product/X4_Soul_Infinity_Z/recovery.img`, 16,592,896 bytes. SHA-256: `bebce5fd9930b6826f35706f6330aea7e7340ec2d0d5c0b4a619fed6c613e2c3`.
- User tested this image and reports the behavior is unchanged: black screen followed by Android reboot. This disproves the mountpoint addition as a sufficient fix. The image is not known to be the one that was actually booted because no post-test hash or new pstore log has been supplied.
- Open: retrieve the latest attempt's `console-ramoops` on the host and inspect around the fatal/reboot lines; confirm the flashed image hash. Do not flash automatically.

## 2026-12-16 (TWRP UI startup)
- User reports the latest image now remains in recovery and ADB identifies it as `omni_X4_Soul_Infinity_Z`, but the display remains at the boot screen.
- Read-only ADB inspection showed `/tmp/recovery.log` with repeated TWRP crashes during UI startup. Relevant lines: minui cannot open `/dev/graphics/fb0`; it later reaches `Checking resolution...` and recovery receives SIGSEGV. The kernel exposes framebuffer `0 mtkfb` at `/dev/fb0` (`/sys/class/graphics/fb0/uevent` reports `DEVNAME=fb0`), and `/dev/graphics` is absent. `init.svc.recovery` is `running` because init restarts the crashing service.
- Fix: added `recovery/root/init.recovery.mt6755.rc`; its `on early-init` action creates `/dev/graphics` and symlinks `/dev/graphics/fb0` to `/dev/fb0`. Verified `init.rc` imports `/init.recovery.${ro.hardware}.rc`, the built root contains `init.recovery.mt6755.rc`, and recovery ramdisk cpio includes it.
- Build command: `docker run --rm -v /home/geo/twrp-build:/src -v /home/geo/.ccache-twrp:/ccache -v /home/geo/allview-port/device/allview:/src/device/allview -v /home/geo/.gitconfig:/home/builder/.gitconfig:ro twrp-builder bash -lc 'set -o pipefail; source build/envsetup.sh && lunch omni_X4_Soul_Infinity_Z-eng && mka recoveryimage 2>&1 | tee -a build.log'`.
- Build succeeded. Image: `/home/geo/twrp-build/out/target/product/X4_Soul_Infinity_Z/recovery.img`, 16,592,896 bytes. SHA-256: `8ba9d9249b31650e827ce5db8fecdb6edb46586fb5851abeaf6ff7f143985ccb`.
- On-device behavior of this framebuffer path fix is UNVERIFIED. User must test; do not flash automatically. If UI remains stuck, collect the new `/tmp/recovery.log` and the visible screen result.

## 2026-12-16 (recovery input devices)
- User reports TWRP UI appeared after about seven minutes, but touchscreen and hardware keys did not work; phone remains in recovery with ADB access.
- Read-only ADB inspection: `/proc/bus/input/devices` lists the `mtk-kpd` hardware keypad as event1, but `/dev/input` and all `/dev/input/event*` nodes are absent. Sysfs exposes `/sys/class/input/event0` through `event6`.
- Touchscreen is separately unresolved: I2C device `0-005d` is named `cap_touch`, has no bound driver link, and no touchscreen input device is registered. Earlier pstore logs showed Goodix/gt1x probe/version-read failures. The live `dmesg` query returned no matching lines.
- Fix for hardware-key node creation: added `mkdir /dev/input 0755 root root` to `recovery/root/init.recovery.mt6755.rc` alongside the framebuffer setup, before ueventd starts.
- Build command: `docker run --rm -v /home/geo/twrp-build:/src -v /home/geo/.ccache-twrp:/ccache -v /home/geo/allview-port/device/allview:/src/device/allview -v /home/geo/.gitconfig:/home/builder/.gitconfig:ro twrp-builder bash -lc 'set -o pipefail; source build/envsetup.sh && lunch omni_X4_Soul_Infinity_Z-eng && mka recoveryimage 2>&1 | tee -a build.log'`.
- Build succeeded. Image: `/home/geo/twrp-build/out/target/product/X4_Soul_Infinity_Z/recovery.img`, 16,592,896 bytes. SHA-256: `e51ddbe36b6edeccf4b0de32c2ded0e9f77ec53382414ec37cb9a60f4d6732ff`.
- This input-directory change is not yet boot-tested. Touchscreen driver support remains UNVERIFIED; do not flash automatically.
- Follow-up while the user remained in recovery: read-only ADB showed `/dev/input/event0` through `event6` already populated, with `event1` mapped to `mtk-kpd`. `adb shell getevent -pl /dev/input/event1` reports `KEY_VOLUMEDOWN`, `KEY_VOLUMEUP`, and `KEY_POWER` capabilities. No manual `mknod` or recovery-process kill was performed. User confirms the hardware keys work in TWRP. The event nodes are live character devices, not persistent logs; a `getevent -lt` capture only prints events while keys are pressed.
- User reports stock recovery also has no touchscreen. This points away from a TWRP-only UI issue. While recovery was active, copied pstore using `adb exec-out cat /sys/fs/pstore/console-ramoops > /tmp/touch-console-ramoops.txt` and filtered on the host. It shows `gt1x_read_version` checksum failures, `Get chip type failed`, and `gt1x: probe of 0-005d failed with error -1`; no touch input device is registered. ADB sysfs inspection shows the I2C device name `cap_touch` with no bound driver. Next compare against a normal Android boot to determine whether the driver binds and touch input registers there.

## 2026-12-16 (TWRP input boot-mode behavior)
- User clarifies the desired setup is out-of-box input, with no helper script or manual node-creation commands. User reports `fastboot boot recovery.img` starts the same recovery image in a mode where touchscreen works; stock recovery boot does not have touch. The Goodix driver therefore appears to be disabled or failing specifically on the recovery-boot path. The current device is in recovery mode; Codex did not reboot or modify it during this update.
- User reports hardware buttons work after manually enumerating `/sys/class/input/event*`, creating `/dev/input/event*` with each sysfs major/minor, setting mode 0660, and restarting the recovery process. This clarifies that the earlier `mkdir /dev/input` init change alone was insufficient: ueventd must also be told to create input device nodes.
- Added `recovery/root/ueventd.rc` with an `input` subsystem rule (`devname uevent_devpath`, `dirname /dev/input`) and `/dev/input/* 0660 root input` permissions. Existing early-init rule creates `/dev/input` before ueventd starts.
- Build command: `docker run --rm -v /home/geo/twrp-build:/src -v /home/geo/.ccache-twrp:/ccache -v /home/geo/allview-port/device/allview:/src/device/allview -v /home/geo/.gitconfig:/home/builder/.gitconfig:ro twrp-builder bash -lc 'set -o pipefail; source build/envsetup.sh && lunch omni_X4_Soul_Infinity_Z-eng && mka recoveryimage 2>&1 | tee -a build.log'`.
- Build succeeded. Verified `ramdisk-recovery.cpio` includes `ueventd.rc`. Image: `/home/geo/twrp-build/out/target/product/X4_Soul_Infinity_Z/recovery.img`, 16,592,896 bytes. SHA-256: `40ec00980e15b681c1bec334dda89238e7d83470b2a616530cb201e81db96776`.
- Automatic input-node creation in this image is UNVERIFIED. Next test via `fastboot boot` and check `ls -l /dev/graphics /dev/input` without manual `mknod`; touch in recovery-boot mode remains an unresolved kernel/boot-mode limitation. Do not flash automatically.
- User tested and clarified both boot paths: framebuffer/display work in both. With `fastboot boot`, hardware keys and touchscreen both work out of the box. When entering recovery through the reboot/recovery-key path (including via the bootloader), neither input method works out of the box. This confirms the tested `ueventd`/input-node setup on the fastboot-boot path, but leaves input behavior in recovery mode unresolved; touchscreen is suspected to be disabled by the kernel's recovery-mode path.
