# buildroot-sun8i-t153

Upstream Buildroot `2026.08.3` `br2-external` tree for **Allwinner T153 (`sun8i-t153`) / Alientek ATK-DLT153S** (`alientek_atk_dlt153s_defconfig`).

- Mainline U-Boot `v2026.10` (open-source SPL + ARMv7 PSCI v1.0 + U-Boot Proper)
- Mainline Linux `v7.3.11` (`CONFIG_RPMSG_VIRTIO/CHAR/CTRL=y` enabled for E907 Zephyr)
- SPI-NAND UBI/UBIFS (`GD5F4GM8UEYIG`: 512 MiB, PEB 128 KiB, Page 2048B, LEB 126976B), initramfs, and SD card images

Full build modes (`local.mk` and reproducible tarball+patches), image descriptions, safe `xfel` RAM boot, and SPI-NAND flashing instructions are maintained in:

- [`docs/buildroot.md`](https://github.com/0b1000/manifest-sun8i-t153/blob/main/docs/buildroot.md) (or `docs/buildroot.md` in a `repo sync` workspace)

## Using Release Images

Each [GitHub Release](https://github.com/0b1000/buildroot-sun8i-t153/releases) (e.g. `2026.08.3`) provides 4 timestamped files per build (`<ver>` = `<tag>-<YYYYMMDD-HHMM>` UTC):

- `atk-dlt153s-spinand-<ver>.tar.xz` — SPI-NAND images (`sunxi-spl.bin`, `u-boot-sunxi-with-spl.fit.fit`, `rootfs.ubi`, `boot.itb`, `rootfs.ubifs`, inner `SHA256SUMS`)
- `atk-dlt153s-sdcard-<ver>.img.xz` — TF / SD card image (`u-boot-sunxi-with-spl.bin` + pure-ext4 `boot.ext4` + `rootfs.ext4`)
- `atk-dlt153s-ramboot-<ver>.tar.xz` — RAM boot / PXE files (`u-boot.bin`, `zImage`, `.dtb`, `.dtbo`, `rootfs.cpio.gz`, inner `SHA256SUMS`)
- `SHA256SUMS-<ver>.txt` — checksums for the 3 archives above

Verify downloaded archives:

```bash
sha256sum -c SHA256SUMS-<ver>.txt
```

- **TF / SD Card** (replace `/dev/sdX` with your card device):
  ```bash
  xz -dc atk-dlt153s-sdcard-<ver>.img.xz | sudo dd of=/dev/sdX bs=4M status=progress conv=fsync
  ```
- **SPI-NAND (`GD5F4GM8UEYIG`, 4 partitions)** — standalone `xfel` commands (requires **cold power-on FEL**; raw `xfel spinand write` does not skip factory bad blocks):
  ```bash
  tar -xf atk-dlt153s-spinand-<ver>.tar.xz && cd atk-dlt153s-spinand-<ver>
  sha256sum -c SHA256SUMS

  # mtd0 (spl): write two redundant copies at 0x0 and 0x20000
  xfel spinand erase 0x0 0x40000
  xfel spinand write 0x0 sunxi-spl.bin
  xfel spinand write 0x20000 sunxi-spl.bin

  # mtd1 (uboot)
  xfel spinand erase 0x40000 0x180000
  xfel spinand write 0x40000 u-boot-sunxi-with-spl.fit.fit

  # mtd2 (env): clear saved environment
  xfel spinand erase 0x1c0000 0x40000

  # mtd3 (ubi): fm_seed + boot + rootfs + data[autoresize]
  xfel spinand erase 0x200000 0x1fe00000
  xfel spinand write 0x200000 rootfs.ubi

  xfel reset
  ```
  - Update only `boot.itb` from running Linux (keeps `/data`): `ubiupdatevol /dev/ubi0_0 boot.itb`.
  - If you have the `manifest-sun8i-t153` workspace, prefer `./build.sh xfel flash all|boot|rootfs` (supports warm FEL ECC and bad-block skipping).
- **Safe RAM-only boot (`xfel`)**:
  ```bash
  tar -xf atk-dlt153s-ramboot-<ver>.tar.xz && cd atk-dlt153s-ramboot-<ver>
  sha256sum -c SHA256SUMS
  xfel ddr atk-dlt153s
  xfel write 0x43500000 u-boot.bin
  xfel write 0x46000000 zImage
  xfel write 0x43000000 sun8i-t153-atk-dlt153s.dtb
  xfel write 0x49000000 rootfs.cpio.gz
  xfel exec 0x43500000
  ```
  Then at the U-Boot prompt run `bootz 0x46000000 0x49000000:<rootfs.cpio.gz_hex_size> 0x43000000`.
- **Optional ESP-Hosted SPI2 overlay**: in U-Boot run `setenv fit_conf conf-esp-hosted-spi && saveenv` (SPI-NAND) or select the second entry in `extlinux.conf` (TF card).

## Docker & GitHub Actions

- **Pull prebuilt image (GHCR)** (updated automatically by `.github/workflows/docker.yml` when `Dockerfile` changes):
  ```bash
  docker pull ghcr.io/0b1000/buildroot-sun8i-t153:latest
  ```
- **Or build image locally** (tag it the same name, or swap the image name below):
  ```bash
  docker build --build-arg UID="$(id -u)" --build-arg GID="$(id -g)" -t ghcr.io/0b1000/buildroot-sun8i-t153:latest .
  ```
- **Run Buildroot in Docker** (tarball + patches mode; clone upstream Buildroot `2026.08.3` into `../buildroot-2026.08`):
  ```bash
  mkdir -p output dl
  docker run --rm --user "$(id -u):$(id -g)" -e HOME=/tmp \
    -v "$PWD:/work/br2-ext:ro" \
    -v "$PWD/../buildroot-2026.08:/work/buildroot:ro" \
    -v "$PWD/output:/work/out" \
    -v "$PWD/dl:/work/dl" \
    ghcr.io/0b1000/buildroot-sun8i-t153:latest bash -lc '
      make -C /work/buildroot O=/work/out BR2_EXTERNAL=/work/br2-ext BR2_DL_DIR=/work/dl alientek_atk_dlt153s_defconfig &&
      make -C /work/buildroot O=/work/out BR2_EXTERNAL=/work/br2-ext BR2_DL_DIR=/work/dl BR2_JLEVEL="$(nproc)"
    '
  ```
- **GitHub Actions Release**: `.github/workflows/build.yml` runs on version tag pushes (e.g. `2026.08.3`) or manual `workflow_dispatch`, reuses the GHCR image (falling back to local `docker build` if unpublished), and uploads SPI-NAND, TF card, and RAM/PXE artifacts with `SHA256SUMS` to the release.
