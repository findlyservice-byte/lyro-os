# LYRO OS for the Samsung Galaxy Grand Prime LTE, candidate SM-G530FZ.
# Device-specific Android 7.1.2 / ARMv7 ROM; this is not a GSI.
$(call inherit-product, device/samsung/gprimeltexx/lineage.mk)
$(call inherit-product, vendor/lyro/lyro-grand-prime.mk)

PRODUCT_NAME := lyro_gprimeltexx
PRODUCT_DEVICE := gprimeltexx
PRODUCT_BRAND := LYRO
PRODUCT_MANUFACTURER := LYRO
PRODUCT_MODEL := LYRO OS
PRODUCT_CHARACTERISTICS := phone
