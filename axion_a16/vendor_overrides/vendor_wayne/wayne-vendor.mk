#
# Xiaomi Mi 6X (wayne) proprietary files - Android 15 (AOSPA vauxite)
#

PRODUCT_SOONG_NAMESPACES += \
    vendor/xiaomi/wayne

PRODUCT_COPY_FILES += \
    vendor/xiaomi/wayne/proprietary/vendor/etc/MIUI_DualCamera_watermark.png:$(TARGET_COPY_OUT_VENDOR)/etc/MIUI_DualCamera_watermark.png

PRODUCT_PACKAGES += \
    fingerprint.sdm660 \
    fingerprint.fpc.default \
    fingerprint.goodix.default \
    libgf_ca \
    libgf_hal \
    libvendor.goodix.hardware.fingerprint@1.0-service \
    libvendor.goodix.hardware.fingerprint@1.0

PRODUCT_PACKAGES += \
    com.fingerprints.extension@1.0.vendor
