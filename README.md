# Xiaomi Mi 6X (`wayne`) — Android 15 (AOSPA `vauxite` `r16-SIGNED`) Patches & Manifest

Clean patches, kernel diff/untracked files, and `local_manifests/wayne.xml` for building Android 15 ROMs on **Xiaomi Mi 6X (`wayne`, A-only)**.

> **Security:** Private signing keys (`.pk8` / `.x509.pem`) are **NOT** included here. Keep them backed up offline in a private, encrypted location.

## Branches

| Branch | Target | Device & Common Trees |
|---|---|---|
| [`axion-16`](https://github.com/faryx/wayne_a15_patches/tree/axion-16) | **AxionOS 2.9 NOESIS (Android 16)** + Camera Gralloc Fix | [`wayne (axion-16)`](https://github.com/faryx/android_device_xiaomi_wayne/tree/axion-16) · [`sdm660-common (axion-16)`](https://github.com/faryx/android_device_xiaomi_sdm660-common/tree/axion-16) |
| **`main`** *(current)* | **AOSPA `vauxite` (Android 15 `r16-SIGNED`)** | [`wayne (aospa-15)`](https://github.com/faryx/android_device_xiaomi_wayne/tree/aospa-15) · [`sdm660-common (aospa-15)`](https://github.com/faryx/android_device_xiaomi_sdm660-common/tree/aospa-15) |

## Separate Repositories
- Device tree (`wayne`): `https://github.com/faryx/android_device_xiaomi_wayne` (branch `aospa-15`)
- Common tree (`sdm660-common`): `https://github.com/faryx/android_device_xiaomi_sdm660-common` (branch `aospa-15`)
- Patches & manifest: `https://github.com/faryx/wayne_a15_patches` (branch `main`)

## Upstream Base Commit Hashes
- `device/xiaomi/wayne`: `0b56b70` (`LineageOS/android_device_xiaomi_wayne`)
- `device/xiaomi/sdm660-common`: `309ce2e` (`LineageOS/android_device_xiaomi_sdm660-common`)
- `kernel/xiaomi/sdm660`: `0eaf76b31` (`LineageOS/android_kernel_xiaomi_sdm660`) — upgraded to `4.19.325-cip137-st21-perf` + NonGKI patches + `f2fs`/`msm_serial_hs`/`mdss_smmu`/`throne_tracker` fixes
- `vendor/xiaomi/wayne`: `a6d4417` (`TheMuppets/proprietary_vendor_xiaomi_wayne`)
- `vendor/xiaomi/wayne-common`: `7d6fe29` (`TheMuppets/proprietary_vendor_xiaomi_wayne-common`)
- `vendor/xiaomi/sdm660-common`: `79c18dc` (`TheMuppets/proprietary_vendor_xiaomi_sdm660-common`)

## Restore Quickstart
1. Copy `local_manifests/wayne.xml` to `.repo/local_manifests/wayne.xml` and run `repo sync`.
2. For each `.patch` in `patches/`:
   ```bash
   git -C <repo_path> apply <patch_file>
   ```
   and extract any matching `*_untracked.tar.gz` into `<repo_path>/`.
3. For `kernel/xiaomi/sdm660` (starting from commit `0eaf76b31`):
   ```bash
   git -C kernel/xiaomi/sdm660 apply patches/kernel_xiaomi_sdm660_r16.patch
   tar -xzf patches/kernel_untracked_r16.tar.gz -C kernel/xiaomi/sdm660
   ```
4. Re-sign target files with your offline backup keys (`sign_target_files_apks -v -o -d <keydir>`).
