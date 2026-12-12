# LYRO OS product registration.
#
# The ARM64 GSI is the mobile release target. The x86_64 Goldfish target is
# retained only for internal emulator/UI testing.

PRODUCT_MAKEFILES := \
    $(LOCAL_DIR)/products/lyro_gsi_arm64.mk \
    $(LOCAL_DIR)/products/lyro_x86_64.mk \
    $(LOCAL_DIR)/products/lyro_gprimeltexx.mk

COMMON_LUNCH_CHOICES := \
    lyro_gsi_arm64-userdebug \
    lyro_x86_64-userdebug \
    lyro_gprimeltexx-userdebug
