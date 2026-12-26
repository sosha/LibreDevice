# device.mk - BLU Pure XL (MT6795)

$(call inherit-product, $(SRC_TARGET_DIR)/product/full_base.mk)
$(call inherit-product, vendor/blu/pure-xl/pure-xl-vendor.mk)

PRODUCT_NAME := blu_pure_xl
PRODUCT_DEVICE := pure-xl
PRODUCT_BRAND := BLU
PRODUCT_MODEL := BLU Pure XL

# Firmware
PRODUCT_COPY_FILES += \
    firmware/WIFI_RAM_CODE_MT6630:system/etc/firmware/WIFI_RAM_CODE_MT6630 \
    firmware/modem_1_lwg_n.img:system/etc/firmware/modem_1_lwg_n.img
