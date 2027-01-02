#!/usr/bin/env bash
set -euo pipefail

# Apply all verified AxionOS 2.9 (Android 16) patches for Xiaomi Mi 6X (wayne)
# after `repo sync` using local_manifests/wayne.xml (axion-16).
#
# Usage:
#   ./axion_a16/apply_axion_a16.sh [ROM_DIR]

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
ROM_DIR="${1:-$HOME/axionos}"

if [[ ! -d "${ROM_DIR}/kernel/xiaomi/sdm660" ]]; then
    echo "ERROR: ROM_DIR does not look like a synced AxionOS tree: ${ROM_DIR}" >&2
    exit 1
fi

apply_git_patch() {
    local target="$1"
    local patch_file="$2"
    if [[ ! -d "${ROM_DIR}/${target}" ]]; then
        echo "ERROR: Missing target repo ${ROM_DIR}/${target}" >&2
        exit 1
    fi
    if git -C "${ROM_DIR}/${target}" apply --reverse --check "${patch_file}" >/dev/null 2>&1; then
        echo "[SKIP] Already applied: ${target} ($(basename "${patch_file}"))"
    else
        echo "[APPLY] ${target} <- $(basename "${patch_file}")"
        git -C "${ROM_DIR}/${target}" apply "${patch_file}"
    fi
}

echo "=== 1. Applying kernel base r16 patch + untracked kernel modules (KernelSU/SuSFS/Baseband-guard/Re:Kernel) ==="
KERNEL_DIR="${ROM_DIR}/kernel/xiaomi/sdm660"
if [[ ! -d "${KERNEL_DIR}/KernelSU" ]]; then
    git -C "${KERNEL_DIR}" checkout -- . 2>/dev/null || true
    git -C "${KERNEL_DIR}" apply --whitespace=nowarn "${REPO_ROOT}/patches/kernel_xiaomi_sdm660_r16.patch"
    tar -xzf "${REPO_ROOT}/patches/kernel_untracked_r16.tar.gz" -C "${KERNEL_DIR}"
    echo "[OK] Applied r16 kernel base + untracked sources"
else
    echo "[SKIP] Kernel r16 untracked sources already present in ${KERNEL_DIR}"
fi

echo "=== 2. Applying AxionOS A16 kernel delta (diagfwd_socket.c, sdm660.dtsi, sdm660-mtp-wayne.dts, .scmversion) ==="
cp -f "${SCRIPT_DIR}/kernel_delta/diagfwd_socket.c" "${KERNEL_DIR}/drivers/char/diag/diagfwd_socket.c"
cp -f "${SCRIPT_DIR}/kernel_delta/sdm660.dtsi" "${KERNEL_DIR}/arch/arm64/boot/dts/vendor/qcom/sdm660.dtsi"
cp -f "${SCRIPT_DIR}/kernel_delta/sdm660-mtp-wayne.dts" "${KERNEL_DIR}/arch/arm64/boot/dts/vendor/qcom/sdm660-mtp-wayne.dts"
cp -f "${SCRIPT_DIR}/kernel_delta/dot_scmversion" "${KERNEL_DIR}/.scmversion"

echo "=== 3. Applying vendor overrides (Android.bp / vendor makefiles) ==="
cp -f "${SCRIPT_DIR}/vendor_overrides/vendor_wayne/Android.bp" "${ROM_DIR}/vendor/xiaomi/wayne/Android.bp"
cp -f "${SCRIPT_DIR}/vendor_overrides/vendor_wayne/wayne-vendor.mk" "${ROM_DIR}/vendor/xiaomi/wayne/wayne-vendor.mk"
cp -f "${SCRIPT_DIR}/vendor_overrides/vendor_wayne_common/Android.bp" "${ROM_DIR}/vendor/xiaomi/wayne-common/Android.bp"
cp -f "${SCRIPT_DIR}/vendor_overrides/vendor_wayne_common/wayne-common-vendor.mk" "${ROM_DIR}/vendor/xiaomi/wayne-common/wayne-common-vendor.mk"
cp -f "${SCRIPT_DIR}/vendor_overrides/vendor_sdm660/Android.bp" "${ROM_DIR}/vendor/xiaomi/sdm660-common/Android.bp"
cp -f "${SCRIPT_DIR}/vendor_overrides/vendor_sdm660/sdm660-common-vendor.mk" "${ROM_DIR}/vendor/xiaomi/sdm660-common/sdm660-common-vendor.mk"

echo "=== 4. Patching camera.sdm660.so Gralloc ABI (+0x34/+0x38 -> +0x48/+0x4c) ==="
python3 "${SCRIPT_DIR}/camera_fix/patch_camera_sdm660.py" \
    "${ROM_DIR}/vendor/xiaomi/wayne-common/proprietary/vendor/lib/hw/camera.sdm660.so"

echo "=== 5. Applying AxionOS A16 ROM patches ==="
apply_git_patch "device/axion/common" "${SCRIPT_DIR}/patches/device_axion_common.patch"
apply_git_patch "device/lineage/sepolicy" "${SCRIPT_DIR}/patches/device_lineage_sepolicy.patch"
apply_git_patch "system/core" "${SCRIPT_DIR}/patches/system_core.patch"
apply_git_patch "system/sepolicy" "${SCRIPT_DIR}/patches/system_sepolicy.patch"
apply_git_patch "vendor/lineage" "${SCRIPT_DIR}/patches/vendor_lineage.patch"

echo "=== DONE: AxionOS A16 tree at ${ROM_DIR} is patched and ready to build ==="
