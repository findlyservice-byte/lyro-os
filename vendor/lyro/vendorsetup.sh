# Legacy LineageOS 14.1 uses add_lunch_combo from sourced vendorsetup.sh files.
# Modern AOSP does not need this registration and may not define the helper.
if declare -F add_lunch_combo >/dev/null 2>&1; then
    add_lunch_combo lyro_gprimeltezt-userdebug
fi
