# LYRO OS — x86_64 Android emulator product.
#
# Use AOSP's current 64-bit Goldfish phone emulator product as the hardware/platform foundation.
# This pulls in the modern Goldfish 64-bit vendor configuration and emulator board,
# handheld system components and telephony system components.

$(call inherit-product, device/generic/goldfish/64bitonly/product/sdk_phone64_x86_64.mk)
$(call inherit-product, vendor/lyro/lyro.mk)

PRODUCT_NAME := lyro_x86_64
PRODUCT_DEVICE := emulator64_x86_64
PRODUCT_BRAND := LYRO
PRODUCT_MANUFACTURER := LYRO
PRODUCT_MODEL := LYRO Virtual Device
PRODUCT_CHARACTERISTICS := phone

# Match the relaxed artifact-path policy used by the upstream SDK emulator target.
PRODUCT_ENFORCE_ARTIFACT_PATH_REQUIREMENTS := relaxed

# Make Spanish the first-boot language while retaining English.
PRODUCT_LOCALES := es_ES en_US

# Keep AOSP Launcher3QuickStep installed for Android's recents and
# gesture interaction service. LyroHome wins the HOME role by intent priority.
