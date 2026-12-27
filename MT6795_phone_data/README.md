# BLU Pure XL (MT6795) - Device Tree Bringup

MT6795 (Helio X10) bringup for BLU Pure XL / Gionee Elife E8.
Based on stock firmware extraction.

## Artifacts Extracted

From stock firmware ZIP:
- `stock/MT6795_Android_scatter.txt` - Partition map
- `firmware/modem_1_lwg_n.img`, `dsp_1_lwg_n.bin` - Modem (CCCI)
- `firmware/WIFI_RAM_CODE_MT6630`, `WMT.cfg` - Connectivity (MT6630)
- `docs/reference/stock_boot.dts` + `stock_boot_dtb.dtb` - Original DT
- `docs/reference/*.so` - Camera/HAL reference libs
- `docs/reference/lk_missing.txt` - lk.bin not shipped, LCM inferred

## Device Tree

Source: `arch/arm64/boot/dts/mediatek/mt6795-blu-pure-xl.dts`
- compatible = "blu,pure-xl", "mediatek,mt6795"
- Model: BLU Pure XL
- Memory: 3GB @ 0x40000000 (from lk.bin / stock ROM)
- uart1: console (ttyMT0), i2c1: FT5x06/GT9XX touch, lcm0: Samsung S6E3HA0 WQHD AMOLED CMD
- pinctrl/regulators preserved from stock_boot.dts

Compiled & verified:
```bash
dtc -I dts -O dtb -o mt6795-blu-pure-xl.dtb MT6795_stock_boot.dts
```
