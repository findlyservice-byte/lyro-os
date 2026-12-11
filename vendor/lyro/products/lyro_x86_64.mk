# LYRO OS — x86_64 Android emulator product.
#
# Use AOSP's phone emulator product as the hardware/platform foundation.
# This pulls in the goldfish emulator vendor configuration, emulator board,
# handheld system components and telephony system components.

$(call inherit-product, $(SRC_TARGET_DIR)/product/sdk_phone_x86_64.mk)
$(call inherit-product, vendor/lyro/lyro.mk)

PRODUCT_NAME := lyro_x86_64
PRODUCT_DEVICE := emulator_x86_64
PRODUCT_BRAND := LYRO
PRODUCT_MANUFACTURER := LYRO
PRODUCT_MODEL := LYRO Virtual Device
PRODUCT_CHARACTERISTICS := phone

# Match the relaxed artifact-path policy used by the upstream SDK emulator target.
PRODUCT_ENFORCE_ARTIFACT_PATH_REQUIREMENTS := relaxed

# Make Spanish the first-boot language while retaining English.
PRODUCT_LOCALES := es_ES en_US

# LYRO Home replaces the generic AOSP launcher for this product.
# sdk_phone_x86_64 inherits Launcher3QuickStep from handheld_system_ext.mk.
PRODUCT_PACKAGES := $(filter-out Launcher3QuickStep Launcher3,$(PRODUCT_PACKAGES))

# Branded native Android startup animation. The integration script generates
# this ZIP before the AOSP product makefiles are evaluated.
PRODUCT_COPY_FILES += \
    vendor/lyro/bootanimation/bootanimation.zip:$(TARGET_COPY_OUT_SYSTEM)/media/bootanimation.zip
