# ARCHIVED — old Linux/device-tree agent instructions

> **This file is historical.** It described the abandoned "mainline Linux + Alpine"
> goal. The project is now an AArch64 assembly OS. See `../../PLAN.md` and
> `../AGENTS.md`.
>
> Kept because it records the Linux-tree layout and the DWS/camera mapping work,
> which is still useful hardware research.

---

# AGENTS.md - Jules Coding Agent Instructions for MT6795 Pure XL

## Project Overview
BLU Pure XL (P0030WW) / Gionee Elife E8 / Allview X2 Xtreme
SoC: MediaTek MT6795 Helio X10
Goal: Mainline Linux + Alpine with full device tree
Target: arch/arm64/boot/dts/mediatek/mt6795-blu-pure-xl.dts

## Source of Truth Mapping
| Hardware | Truth file | How to map |
|---|---|---|
| GPIOs | codegen.dws (MTK DCT) | scripts/dws_parse.py -> pinctrl |
| I2C devices | cust_i2c.dtsi | i2c1: sensors |
| Camera power | kd_camera_hw.c | regulators in dts |

## Layout Jules Must Follow
- arch/arm64/boot/dts/mediatek/mt6795-blu-pure-xl.dts - MAIN FILE
- arch/arm64/configs/mt6795_purexl_defconfig
- docs/dws/ - put codegen.dws here
- firmware/ - blobs (git-lfs)
- scripts/dws_parse.py - DWS parser

## Build & Verify (Jules VM)
sudo apt-get install gcc-aarch64-linux-gnu device-tree-compiler bc bison flex
make ARCH=arm64 CROSS_COMPILE=aarch64-linux-gnu- mt6795_purexl_defconfig
make ARCH=arm64 CROSS_COMPILE=aarch64-linux-gnu- dtbs
dtc -I dtb -O dts arch/arm64/boot/dts/mediatek/mt6795-blu-pure-xl.dtb

## Rules
1. Never hardcode GPIO numbers, use pinmux with defines
2. Comment every pin: /* from codegen.dws: GPIO123 = LCM_RST */
3. One hardware block per PR
4. Commit msg: "mt6795: purexl: add {block} from {source}"
5. No binary blobs in commits

## Decompiling Tasks Jules CAN Do
When user says "decompile IMG", Jules should:

1. Check stock/ folder for boot.img / system.img
2. Run:
   simg2img stock/system.img stock/system_raw.img
   mkdir -p /tmp/system && sudo mount -o loop stock/system_raw.img /tmp/system
   # copy blobs: cp /tmp/system/etc/firmware/* firmware/
   # copy libs: cp /tmp/system/lib/libcam*.so docs/reference/

3. For boot.img:
   unpackbootimg -i stock/boot.img -o /tmp/boot_unpack
   extract-dtb /tmp/boot_unpack/boot.img-zImage -> arch/arm64/boot/dts/

4. Output list of extracted files to PR description
