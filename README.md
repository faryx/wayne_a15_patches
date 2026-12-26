# Xiaomi Mi 6X (`wayne`) — Android 15 (AOSPA `vauxite` `r16-SIGNED`) Backup

Clean backup of all modified device trees, kernel diff/untracked files, vendor diffs, framework/AOSPA patches, and `local_manifests/wayne.xml`.

> **Security:** Private signing keys (`.pk8` / `.x509.pem`) are **NOT** included here. Keep them backed up offline in a private, encrypted location.

## Base Commit Hashes
- `device/xiaomi/wayne`: `0b56b70` (`LineageOS/android_device_xiaomi_wayne`)
- `device/xiaomi/sdm660-common`: `309ce2e` (`LineageOS/android_device_xiaomi_sdm660-common`)
- `kernel/xiaomi/sdm660`: `0eaf76b31` (`LineageOS/android_kernel_xiaomi_sdm660`) — upgraded to `4.19.325-cip137-st21-perf` + NonGKI patches + `f2fs`/`msm_serial_hs`/`mdss_smmu`/`throne_tracker` fixes
- `vendor/xiaomi/wayne`: `a6d4417` (`TheMuppets/proprietary_vendor_xiaomi_wayne`)
- `vendor/xiaomi/wayne-common`: `7d6fe29` (`TheMuppets/proprietary_vendor_xiaomi_wayne-common`)
- `vendor/xiaomi/sdm660-common`: `79c18dc` (`TheMuppets/proprietary_vendor_xiaomi_sdm660-common`)

## Contents
- `device_xiaomi_wayne/` — clean device tree (no `.bak` files)
- `device_xiaomi_sdm660-common/` — clean common device tree (no `.bak` files)
- `local_manifests/wayne.xml` — ready for `.repo/local_manifests/`
- `patches/`:
  - `kernel_xiaomi_sdm660_r16.patch` + `kernel_untracked_r16.tar.gz` (`34` untracked files; note `kernel_untracked_r16.tar.gz` is ~82 MB)
  - `device_qcom_sepolicy-legacy-um.patch` + `_untracked.tar.gz`
  - `packages_apps_ParanoidSystemUI.patch`
  - `system_update_engine.patch` + `_untracked.tar.gz`
  - `vendor_aospa.patch`
  - `vendor_qcom_opensource_dataservices.patch` + `_untracked.tar.gz`
  - `vendor_xiaomi_wayne.patch`
  - `vendor_xiaomi_wayne-common.patch`
  - `vendor_xiaomi_sdm660-common.patch`

## Restore Quickstart (on a fresh ROM source tree)
1. Copy `device_xiaomi_wayne/` → `device/xiaomi/wayne/` and `device_xiaomi_sdm660-common/` → `device/xiaomi/sdm660-common/`.
2. For each `.patch` in `patches/`:
   ```bash
   git -C <repo_path> apply <patch_file>
   ```
   And extract any matching `*_untracked.tar.gz` into `<repo_path>/`.
3. For `kernel/xiaomi/sdm660` (starting from commit `0eaf76b31`):
   ```bash
   git -C kernel/xiaomi/sdm660 apply patches/kernel_xiaomi_sdm660_r16.patch
   tar -xzf patches/kernel_untracked_r16.tar.gz -C kernel/xiaomi/sdm660
   ```
4. Re-sign target files with your offline backup keys (`sign_target_files_apks -v -o -d <keydir>`).
