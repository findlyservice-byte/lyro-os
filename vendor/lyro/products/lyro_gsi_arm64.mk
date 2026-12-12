# LYRO OS — ARM64 Generic System Image for compatible Treble phones.
#
# This builds the generic Android system partition for ARM64 phones. It relies
# on the device's existing boot, kernel and vendor implementation; it is not
# a complete device-specific firmware package.

$(call inherit-product, $(SRC_TARGET_DIR)/gsi_arm64.mk)
$(call inherit-product, vendor/lyro/lyro.mk)

PRODUCT_NAME := lyro_gsi_arm64
PRODUCT_DEVICE := gsi_arm64
PRODUCT_BRAND := LYRO
PRODUCT_MANUFACTURER := LYRO
PRODUCT_MODEL := LYRO OS GSI
PRODUCT_CHARACTERISTICS := phone

# Match the GSI's relaxed artifact-path policy.
PRODUCT_ENFORCE_ARTIFACT_PATH_REQUIREMENTS := relaxed

# Spanish first; English remains available.
PRODUCT_LOCALES := es_ES en_US
