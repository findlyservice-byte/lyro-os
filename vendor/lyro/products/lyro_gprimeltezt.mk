# LYRO OS for the Samsung Galaxy Grand Prime SM-G530MU.
# Device-specific Android 7.1.2 / ARMv7 ROM; this is not a GSI.
# Retain Samsung's PRODUCT_BRAND / PRODUCT_MODEL for vendor and device checks.
$(call inherit-product, device/samsung/gprimeltezt/lineage.mk)
$(call inherit-product, vendor/lyro/lyro-grand-prime.mk)

PRODUCT_NAME := lyro_gprimeltezt
PRODUCT_DEVICE := gprimeltezt
PRODUCT_CHARACTERISTICS := phone
