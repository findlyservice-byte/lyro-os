# Shared LYRO OS product configuration.
#
# LYRO's visual identity is applied as a product resource overlay so Android
# framework themes inherit the LYRO accent palette without replacing AOSP UI.

PRODUCT_PACKAGE_OVERLAYS += vendor/lyro/overlay

# Native Android boot animation shown while the system is starting.
PRODUCT_COPY_FILES += \
    vendor/lyro/bootanimation/bootanimation.zip:$(TARGET_COPY_OUT_SYSTEM)/media/bootanimation.zip

# LYRO's own home screen is installed as a privileged system package.
PRODUCT_PACKAGES += LyroHome

PRODUCT_PRODUCT_PROPERTIES += \
    ro.lyro.version=0.1.0 \
    ro.lyro.codename=first-light \
    ro.lyro.build.type=development
