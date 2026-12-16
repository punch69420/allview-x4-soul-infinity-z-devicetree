LOCAL_PATH := $(call my-dir)

$(call inherit-product, vendor/omni/config/common.mk)

PRODUCT_PACKAGES += \
    init \
    recovery
