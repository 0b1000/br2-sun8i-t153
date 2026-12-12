#!/bin/sh
set -eu

BOARD_DIR="$(dirname "$0")"

install -d -m 0755 "${TARGET_DIR}/boot/extlinux"
install -m 0644 "${BOARD_DIR}/extlinux.conf" "${TARGET_DIR}/boot/extlinux/extlinux.conf"

# Install reboot-reason helper and /sbin/reboot wrapper for "reboot efex" / "reboot fel"
TARGET_CROSS="${TARGET_CROSS:-${2:-}}"
if [ -z "${TARGET_CROSS}" ]; then
	TARGET_CROSS="$(echo "${HOST_DIR}"/bin/*-linux-*-gcc)"
	TARGET_CROSS="${TARGET_CROSS%gcc}"
fi
TARGET_GCC="${TARGET_CROSS}gcc"
install -d -m 0755 "${TARGET_DIR}/usr/sbin" "${TARGET_DIR}/sbin"
"${TARGET_GCC}" -O2 -Wall -Wextra -o "${TARGET_DIR}/usr/sbin/reboot-reason" "${BOARD_DIR}/reboot-reason.c"
rm -f "${TARGET_DIR}/sbin/reboot"
install -m 0755 "${BOARD_DIR}/reboot-wrapper.sh" "${TARGET_DIR}/sbin/reboot"

# 1-PEB seed image placed in PEB 2 (<64) so UBI Fastmap gets an anchor PEB on first boot
dd if=/dev/zero of="${BINARIES_DIR}/fm_seed.bin" bs=4096 count=1 status=none
