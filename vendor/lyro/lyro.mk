# Shared LYRO OS product configuration.
#
# LYRO's visual identity is applied as a product resource overlay so Android
# framework themes inherit the LYRO accent palette without replacing AOSP UI.

PRODUCT_PACKAGE_OVERLAYS += vendor/lyro/overlay

# Native Android boot animation shown while the system is starting.
PRODUCT_COPY_FILES += \
    vendor/lyro/bootanimation/bootanimation.zip:$(TARGET_COPY_OUT_SYSTEM)/media/bootanimation.zip

# LYRO's own home screen and first-run setup are privileged system packages.
PRODUCT_PACKAGES += LyroHome

# Allow LyroHome to mark Android device/user provisioning complete after setup.
PRODUCT_COPY_FILES += \
    vendor/lyro/permissions/privapp-permissions-lyro.xml:$(TARGET_COPY_OUT_SYSTEM_EXT)/etc/permissions/privapp-permissions-lyro.xml

PRODUCT_PRODUCT_PROPERTIES += \
    ro.lyro.version=0.1.0 \
    ro.lyro.codename=first-light \
    ro.lyro.build.type=development
