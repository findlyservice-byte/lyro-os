# LYRO OS — first x86_64 AOSP product.
#
# Base: AOSP generic x86_64 product.
# This is a real product definition, not an Android application.
# The product becomes buildable after the matching AOSP source tree is synced.

$(call inherit-product, $(SRC_TARGET_DIR)/product/aosp_x86_64.mk)

PRODUCT_NAME := lyro_x86_64
PRODUCT_DEVICE := generic_x86_64
PRODUCT_BRAND := LYRO
PRODUCT_MANUFACTURER := LYRO
PRODUCT_MODEL := LYRO Virtual Device

PRODUCT_BUILD_PROP_OVERRIDES += \
    DeviceName=lyro_x86_64
