# LYRO OS product registration for the Android build system.
#
# This file is discovered by the AOSP product makefile search. It registers
# the first LYRO virtual-device product so it can be selected with lunch.

PRODUCT_MAKEFILES := \
    $(LOCAL_DIR)/products/lyro_x86_64.mk

COMMON_LUNCH_CHOICES := \
    lyro_x86_64-userdebug
