# LYRO OS product registration.
# The Grand Prime legacy ARMv7 ROM and modern ARM64 GSI are separate targets.

PRODUCT_MAKEFILES := \
    $(LOCAL_DIR)/products/lyro_gsi_arm64.mk \
    $(LOCAL_DIR)/products/lyro_x86_64.mk \
    $(LOCAL_DIR)/products/lyro_gprimeltezt.mk

COMMON_LUNCH_CHOICES := \
    lyro_gsi_arm64-userdebug \
    lyro_x86_64-userdebug \
    lyro_gprimeltezt-userdebug
