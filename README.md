# br2-sun8i-t153

Upstream Buildroot `br2-external` tree for the **Allwinner T153 (`sun8i-t153`)** SoC and the **Alientek ATK-DLT153S-NAND** board, integrating:

- **Mainline U-Boot `v2026.10`** (open-source SPL + DDR4 + SPI-NAND + U-Boot Proper)
- **Mainline Linux `v6.18.67`** (`sun8i-t153` SoC drivers & `sun8i-t153-atk-dlt153s-nand.dtb`)
- **SPI-NAND UBI/UBIFS** (`GD5F4GM8UEYIG`: 512 MiB, PEB 128 KiB, Page 2048B, LEB 126976B), **Initramfs** (`rootfs.cpio.gz`), and **SD Card** (`sdcard.img`) images

## Build Modes

### 1. Fast Local Development Build (`local.mk` override)

Uses `LINUX_OVERRIDE_SRCDIR` and `UBOOT_OVERRIDE_SRCDIR` in `local.mk` to build directly from the local verified git repositories (`kernel/linux-6.18.67` and `u-boot-mainline`), skipping upstream tarball downloads and patch application:

```bash
make -C buildroot-mainline \
  O=/home/citrus/t153/ATK-DLT153S-SDK/out/buildroot-mainline \
  BR2_EXTERNAL=/home/citrus/t153/ATK-DLT153S-SDK/br2-sun8i-t153 \
  alientek_atk_dlt153s_nand_defconfig

make -C /home/citrus/t153/ATK-DLT153S-SDK/out/buildroot-mainline \
  BR2_PACKAGE_OVERRIDE_FILE=/home/citrus/t153/ATK-DLT153S-SDK/br2-sun8i-t153/local.mk
```

### 2. Reproducible Upstream Tarball + Patchset Build

Omit `BR2_PACKAGE_OVERRIDE_FILE`. Buildroot downloads upstream Linux `v6.18.67` and U-Boot `v2026.10` tarballs and applies the exported `git format-patch` series in:

- `board/alientek/atk-dlt153s-nand/patches/linux/`
- `board/alientek/atk-dlt153s-nand/patches/uboot/`

```bash
make -C buildroot-mainline \
  O=/home/citrus/t153/ATK-DLT153S-SDK/out/buildroot-mainline \
  BR2_EXTERNAL=/home/citrus/t153/ATK-DLT153S-SDK/br2-sun8i-t153 \
  alientek_atk_dlt153s_nand_defconfig

make -C /home/citrus/t153/ATK-DLT153S-SDK/out/buildroot-mainline -j$(nproc)
```

## Generated Images (`out/buildroot-mainline/images/`)

| File | Description |
| --- | --- |
| `sunxi-spl.bin` | Open-source U-Boot SPL (SRAM `0x48000`, initializes DDR4 512 MiB) |
| `u-boot.bin` | Mainline U-Boot Proper (`0x43500000`) |
| `u-boot-sunxi-with-spl.bin` | Combined SPL + U-Boot FIT image |
| `zImage` | Mainline Linux `v6.18.67` compressed ARM kernel |
| `sun8i-t153-atk-dlt153s-nand.dtb` | Device Tree with SPI-NAND `fixed-partitions` (`spl`, `uboot`, `env`, `ubi`) |
| `rootfs.cpio.gz` | Gzipped initramfs for zero-flash `xfel` RAM boot |
| `rootfs.ubifs` / `rootfs.ubi` | SPI-NAND UBIFS/UBI image (`PEB=128KiB`, `Page=2048B`, `LEB=126976B`) |
| `sdcard.img` | Bootable SD card image (`u-boot-sunxi-with-spl.bin` + ext4 rootfs) |

## Safe RAM-Only Boot via `xfel`

With the board in FEL mode (zero flash modification):

```bash
IMG=/home/citrus/t153/ATK-DLT153S-SDK/out/buildroot-mainline/images
OPTEE=/home/citrus/t153/ATK-DLT153S-SDK/device/config/chips/t153/bin/optee_sun8iw22p1.bin

# 1. Run open-source SPL to initialize 512 MiB DDR4 and return to FEL
#    (patch eGON.BT0 -> eGON.FEL at 0x48008 so SPL knows it was invoked via FEL)
~/.local/bin/xfel write 0x48000 "$IMG/sunxi-spl.bin"
~/.local/bin/xfel write32 0x48008 0x4c45462e
~/.local/bin/xfel exec 0x48000

# 2. Load OP-TEE, U-Boot Proper, Linux zImage, DTB, and initramfs into DDR4
~/.local/bin/xfel write 0x42900000 "$OPTEE"
~/.local/bin/xfel write 0x43500000 "$IMG/u-boot.bin"
~/.local/bin/xfel write 0x45000000 "$IMG/zImage"
~/.local/bin/xfel write 0x48000000 "$IMG/sun8i-t153-atk-dlt153s-nand.dtb"
~/.local/bin/xfel write 0x49000000 "$IMG/rootfs.cpio.gz"
```

Then boot via the scratchpad jump stub to OP-TEE (`0x42900000` -> `lr=0x43500000`) and at the U-Boot prompt:

```text
setenv initrd_high 0xffffffff
setenv fdt_high 0xffffffff
setenv bootargs "console=ttyS0,115200 earlycon=uart8250,mmio32,0x02600000 clk_ignore_unused rdinit=/sbin/init"
bootz 0x45000000 0x49000000:<rootfs.cpio.gz_hex_size> 0x48000000
```
