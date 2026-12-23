# br2-sun8i-t153

Upstream Buildroot `2025.02.20` `br2-external` tree for **Allwinner T153 (`sun8i-t153`) / Alientek ATK-DLT153S-NAND** (`alientek_atk_dlt153s_nand_defconfig`).

- Mainline U-Boot `v2026.10` (open-source SPL + ARMv7 PSCI v1.0 + U-Boot Proper)
- Mainline Linux `v7.3.10` (`CONFIG_RPMSG_VIRTIO/CHAR/CTRL=y` enabled for E907 Zephyr)
- SPI-NAND UBI/UBIFS (`GD5F4GM8UEYIG`: 512 MiB, PEB 128 KiB, Page 2048B, LEB 126976B), initramfs, and SD card images

Full build modes (`local.mk` and reproducible tarball+patches), image descriptions, safe `xfel` RAM boot, and SPI-NAND flashing instructions are maintained in:

- [`docs/buildroot.md`](https://github.com/0b1000/manifest-sun8i-t153/blob/main/docs/buildroot.md) (or `docs/buildroot.md` in a `repo sync` workspace)
