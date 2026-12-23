# br2-sun8i-t153-2025.02

Upstream Buildroot `br2-external` tree for the **Allwinner T153 (`sun8i-t153`)** SoC and the **Alientek ATK-DLT153S-NAND** board, integrating:

- **Mainline U-Boot `v2026.10`** (open-source SPL + DDR4 + SPI-NAND + U-Boot Proper)
- **Mainline Linux `v7.3.10`** (`sun8i-t153` SoC drivers & `sun8i-t153-atk-dlt153s-nand.dtb`)
- **SPI-NAND UBI/UBIFS** (`GD5F4GM8UEYIG`: 512 MiB, PEB 128 KiB, Page 2048B, LEB 126976B), **Initramfs** (`rootfs.cpio.gz`), and **SD Card** (`sdcard.img`) images

## Build Modes

`alientek_atk_dlt153s_nand_defconfig` uses Buildroot's built-in **Arm ARM 14.2.rel1** prebuilt toolchain (`BR2_TOOLCHAIN_EXTERNAL_ARM_ARM=y`), which downloads automatically from `developer.arm.com`.

### 1. Fast Local Development Build (`local.mk` override)

Uses `LINUX_OVERRIDE_SRCDIR` and `UBOOT_OVERRIDE_SRCDIR` in `local.mk` to build directly from the local verified git repositories (`linux-7.3` and `u-boot-2026.10`), skipping upstream tarball downloads and patch application:

```bash
# Run from the project root
make -C buildroot-2025.02 \
  O="$(pwd)/out/buildroot-mainline" \
  BR2_EXTERNAL="$(pwd)/br2-sun8i-t153-2025.02" \
  alientek_atk_dlt153s_nand_defconfig

make -C out/buildroot-mainline \
  BR2_PACKAGE_OVERRIDE_FILE="$(pwd)/br2-sun8i-t153-2025.02/local.mk" -j$(nproc)
```

### 2. Reproducible Upstream Tarball + Patchset Build

Omit `BR2_PACKAGE_OVERRIDE_FILE`. Buildroot downloads upstream Linux `v7.3.10` and U-Boot `v2026.10` tarballs and applies the exported `git format-patch` series in:

- `board/alientek/atk-dlt153s-nand/patches/linux/`
- `board/alientek/atk-dlt153s-nand/patches/uboot/`

```bash
# Run from the project root
make -C buildroot-2025.02 \
  O="$(pwd)/out/buildroot-mainline" \
  BR2_EXTERNAL="$(pwd)/br2-sun8i-t153-2025.02" \
  alientek_atk_dlt153s_nand_defconfig

make -C out/buildroot-mainline -j$(nproc)
```

## Generated Images (`out/buildroot-mainline/images/`)

| File | Description |
| :--- | :--- |
| `sunxi-spl.bin` | Open-source U-Boot SPL (SRAM `0x40000`, initializes DDR4 512 MiB) |
| `u-boot.bin` | Mainline U-Boot Proper (`0x43500000`) |
| `u-boot-sunxi-with-spl.bin` | Combined SPL + U-Boot FIT image |
| `u-boot-sunxi-with-spl.fit.fit` | U-Boot Proper FIT image (`mtd1` @ `0x40000`) |
| `kernel.itb` | SHA256-verified FIT image containing `zImage` + DTB (`mtd3`) |
| `zImage` | Mainline Linux `v7.3.10` compressed ARM kernel |
| `sun8i-t153-atk-dlt153s-nand.dtb` | Device Tree with 5 SPI-NAND `fixed-partitions` (`spl`, `uboot`, `env`, `kernel`, `ubi`) |
| `rootfs.cpio.gz` | Gzipped initramfs for zero-flash `xfel` RAM boot |
| `rootfs.ubifs` / `rootfs.ubi` | SPI-NAND UBIFS/UBI image (`PEB=128KiB`, `Page=2048B`, `LEB=126976B`) |
| `sdcard.img` | Bootable SD card image (`u-boot-sunxi-with-spl.bin` + ext4 rootfs) |

## Safe RAM-Only Boot via `xfel`

With the board in FEL mode (zero flash modification; never write SPL to `0x40000` in FEL mode):

```bash
IMG=out/buildroot-mainline/images

# 1. Initialize 512 MiB DDR4 via xfel
xfel ddr atk-dlt153s

# 2. Load 100% open-source U-Boot Proper (ARMv7 PSCI v1.0), Linux zImage, DTB, and initramfs into DDR4
xfel write 0x43500000 "$IMG/u-boot.bin"
xfel write 0x45000000 "$IMG/zImage"
xfel write 0x48000000 "$IMG/sun8i-t153-atk-dlt153s-nand.dtb"
xfel write 0x49000000 "$IMG/rootfs.cpio.gz"
xfel exec 0x43500000
```

At the U-Boot prompt:

```text
setenv initrd_high 0xffffffff
setenv fdt_high 0xffffffff
setenv bootargs "console=ttyS0,115200"
bootz 0x45000000 0x49000000:<rootfs.cpio.gz_hex_size> 0x48000000
```

## Flash SPI-NAND via `xfel`

Enter FEL mode first (e.g., run `reboot efex` on the board), then flash the 5 MTD partitions (`spl`, `uboot`, `env`, `kernel`, `ubi`):

```bash
IMG=out/buildroot-mainline/images
xfel spinand erase 0x0 0x40000 && xfel spinand write 0x0 "$IMG/sunxi-spl.bin" && xfel spinand write 0x20000 "$IMG/sunxi-spl.bin"
xfel spinand erase 0x40000 0x180000 && xfel spinand write 0x40000 "$IMG/u-boot-sunxi-with-spl.fit.fit"
xfel spinand erase 0x1c0000 0x40000
xfel spinand erase 0x200000 0xa00000 && xfel spinand write 0x200000 "$IMG/kernel.itb"
xfel spinand erase 0xc00000 0x1f400000 && xfel spinand write 0xc00000 "$IMG/rootfs.ubi"
xfel reset
```
