#!/bin/sh
set -eu

BOARD_DIR="$(dirname "$0")"
GENIMAGE_CFG="${BOARD_DIR}/genimage.cfg"
WORK_DIR="$(mktemp -d)"
trap 'rm -rf -- "${WORK_DIR}" "${BINARIES_DIR}/kernel.its"' EXIT

# 1. Build SHA256-verified FIT image (boot.itb) for NAND UBI static volume 'boot'
cp -f "${BOARD_DIR}/kernel.its" "${BINARIES_DIR}/kernel.its"
"${HOST_DIR}/bin/mkimage" -f "${BINARIES_DIR}/kernel.its" "${BINARIES_DIR}/boot.itb"

# 2. Assemble 4-volume SPI-NAND UBI image (boot, fm_seed, rootfs, data[autoresize])
sed "s|BINARIES_DIR|${BINARIES_DIR}|g" "${BOARD_DIR}/ubinize.cfg" > "${WORK_DIR}/ubinize.cfg"
"${HOST_DIR}/sbin/ubinize" \
	-o "${BINARIES_DIR}/rootfs.ubi" \
	-m 2048 -p 128KiB -s 2048 \
	"${WORK_DIR}/ubinize.cfg"

# 3. Stage dedicated pure-ext4 TF card boot partition (no FAT, no /boot bloat in UBIFS)
BOOT_DIR="${WORK_DIR}/boot"
install -d -m 0755 "${BOOT_DIR}/extlinux"
install -m 0644 "${BOARD_DIR}/extlinux.conf" "${BOOT_DIR}/extlinux/extlinux.conf"
install -m 0644 "${BINARIES_DIR}/zImage" "${BOOT_DIR}/zImage"
install -m 0644 "${BINARIES_DIR}/sun8i-t153-atk-dlt153s.dtb" "${BOOT_DIR}/sun8i-t153-atk-dlt153s.dtb"
for dtbo in "${BINARIES_DIR}"/*.dtbo; do
	if [ -f "${dtbo}" ]; then
		install -m 0644 "${dtbo}" "${BOOT_DIR}/$(basename "${dtbo}")"
	fi
done

# 4. Build boot.ext4 (root:root ownership) and sdcard.img (SPL+U-Boot @ 8K, ext4 boot @ 1M, ext4 rootfs)
rm -rf "${WORK_DIR}/genimage-tmp"
FAKEROOTDONTTRYCHOWN=1 "${HOST_DIR}/bin/fakeroot" -- "${HOST_DIR}/bin/genimage" \
	--rootpath "${BOOT_DIR}" \
	--tmppath "${WORK_DIR}/genimage-tmp" \
	--inputpath "${BINARIES_DIR}" \
	--outputpath "${BINARIES_DIR}" \
	--config "${GENIMAGE_CFG}"
