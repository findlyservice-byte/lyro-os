# LYRO additions for the legacy LineageOS 14.1 device port.
# Android 7 has no system_ext partition and this branch uses Android.mk.
PRODUCT_PACKAGES += LyroHome

PRODUCT_COPY_FILES += \
    vendor/lyro/bootanimation/bootanimation.zip:system/media/bootanimation.zip \
    vendor/lyro/permissions/privapp-permissions-lyro.xml:system/etc/permissions/privapp-permissions-lyro.xml

PRODUCT_PROPERTY_OVERRIDES += \
    ro.lyro.version=0.1.0 \
    ro.lyro.codename=first-light \
    ro.lyro.build.type=development \
    ro.lyro.device=gprimeltezt \
    ro.config.low_ram=true

PRODUCT_LOCALES := es_ES en_US
