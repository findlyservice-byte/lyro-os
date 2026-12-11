# Shared LYRO OS product configuration.
#
# LYRO's visual identity is applied as a product resource overlay so Android
# framework themes inherit the LYRO accent palette without replacing AOSP UI.

PRODUCT_PACKAGE_OVERLAYS += vendor/lyro/overlay

PRODUCT_PRODUCT_PROPERTIES += \
    ro.lyro.version=0.1.0 \
    ro.lyro.codename=first-light \
    ro.lyro.build.type=development
