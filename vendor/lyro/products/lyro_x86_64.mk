# LYRO OS — x86_64 AOSP emulator product.
#
# This target is the first runnable development target for a virtual device.
# It builds on the official AOSP x86_64 emulator product and adds the
# standard handheld application set plus LYRO's own native home screen.

$(call inherit-product, $(SRC_TARGET_DIR)/product/aosp_x86_64.mk)
$(call inherit-product, $(SRC_TARGET_DIR)/product/handheld_product.mk)
$(call inherit-product, vendor/lyro/lyro.mk)

PRODUCT_NAME := lyro_x86_64
PRODUCT_DEVICE := generic_x86_64
PRODUCT_BRAND := LYRO
PRODUCT_MANUFACTURER := LYRO
PRODUCT_MODEL := LYRO Virtual Device

# Keep the core Android shell present in the first LYRO system image.
PRODUCT_PACKAGES += \
    LyroHome \
    Settings \
    SystemUI
