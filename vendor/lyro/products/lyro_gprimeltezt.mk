# LYRO OS for the Samsung Galaxy Grand Prime G530MU (SM-G530MU).
# Device-specific Android 7.1.2 / ARMv7 ROM; this is not a GSI.
$(call inherit-product, device/samsung/gprimeltezt/lineage.mk)
$(call inherit-product, vendor/lyro/lyro-grand-prime.mk)

PRODUCT_NAME := lyro_gprimeltezt
PRODUCT_DEVICE := gprimeltezt
PRODUCT_BRAND := LYRO
PRODUCT_MANUFACTURER := LYRO
PRODUCT_MODEL := LYRO OS
PRODUCT_CHARACTERISTICS := phone
