# Xiaomi Mi 6X (`wayne`) — AxionOS 2.9 (Android 16 / `lineage-23.2`)

Reproducible manifest, ROM/kernel/vendor patches, and camera Gralloc ABI fix for building **AxionOS 2.9 NOESIS (Android 16)** on Xiaomi Mi 6X (`wayne`, `sdm660`, A-only non-dynamic EXT4, SELinux Enforcing, Vanilla).

## Branches

| Branch | Target | Device & Common Trees |
|---|---|---|
| **`axion-16`** *(current)* | **AxionOS 2.9 NOESIS (Android 16)** + Camera Gralloc Fix | [`wayne (axion-16)`](https://github.com/faryx/android_device_xiaomi_wayne/tree/axion-16) · [`sdm660-common (axion-16)`](https://github.com/faryx/android_device_xiaomi_sdm660-common/tree/axion-16) |
| [`main`](https://github.com/faryx/wayne_a15_patches/tree/main) | **AOSPA `vauxite` (Android 15 `r16-SIGNED`)** | [`wayne (aospa-15)`](https://github.com/faryx/android_device_xiaomi_wayne/tree/aospa-15) · [`sdm660-common (aospa-15)`](https://github.com/faryx/android_device_xiaomi_sdm660-common/tree/aospa-15) |

## Repositories (Branch `axion-16`)
- Device tree: `https://github.com/faryx/android_device_xiaomi_wayne` (`axion-16`)
- Common tree: `https://github.com/faryx/android_device_xiaomi_sdm660-common` (`axion-16`)
- TWRP 3.7.1_12 (A13–A16 FBE + auto dynamic/non-dynamic + `/metadata` ext4 fix): `https://github.com/faryx/android_device_xiaomi_wayne` (`twrp-12.1`)
- Patches & local manifest: `https://github.com/faryx/wayne_a15_patches` (`axion-16`)

## What `axion_a16/apply_axion_a16.sh` Applies
1. **Kernel base (`r16`) + A16 delta (`kernel/xiaomi/sdm660`)**:
   - Kernel 4.19.325 with BakaSU + SuSFS v2.4.0 + Baseband-Guard + Re:Kernel + NoMount + VPNHide
   - `drivers/char/diag/diagfwd_socket.c` fix + `arch/arm64/boot/dts/vendor/qcom/sdm660.dtsi` update
2. **Vendor overrides (`vendor/xiaomi/{wayne,wayne-common,sdm660-common}`)**:
   - Cleaned `Android.bp` / vendor makefiles for Android 16 Soong compatibility
3. **Camera Gralloc ABI fix (`camera.sdm660.so`)**:
   - Patches all 14 Thumb-2 `private_handle_t` offset loads (`+0x34/+0x38` → `+0x48/+0x4c`) in `vendor/xiaomi/wayne-common/proprietary/vendor/lib/hw/camera.sdm660.so` for Android 16 `QtiGrallocPriv.h` (fixes `OMXJpegEncoderPipeline::startSwMemcpy` SIGSEGV on photo capture)
4. **ROM patches (`axion_a16/patches/`)**:
   - `device_axion_common.patch` — guard `vendor_sysfs_*` SELinux rules when `sepolicy_vndr` is absent
   - `device_lineage_sepolicy.patch` — remove `adbroot` policy conflicts & clean user-build SELinux
   - `system_core.patch` — verified boot property hardening in `init/property_service.cpp`
   - `system_sepolicy.patch` — gate `permissive su;` under `userdebug_or_eng`
   - `vendor_lineage.patch` — `build-manifest.xml` fallback, strip `adb_root` & `ro.lineagelegal.url`

## Quick Sync & Build
```bash
mkdir -p ~/axionos && cd ~/axionos
repo init -u https://github.com/AxionAOSP/android.git -b lineage-23.2 --git-lfs
git clone -b axion-16 --depth=1 https://github.com/faryx/wayne_a15_patches.git ~/wayne_axion_patches
mkdir -p .repo/local_manifests
cp -f ~/wayne_axion_patches/local_manifests/wayne.xml .repo/local_manifests/wayne.xml
repo sync -c -j8 --force-sync --no-clone-bundle --no-tags
~/wayne_axion_patches/axion_a16/apply_axion_a16.sh ~/axionos
```

Then place your release signing keys in `~/axionos/vendor/lineage-priv/keys` and build:
```bash
source build/envsetup.sh
axion wayne user va
mka bacon
```
