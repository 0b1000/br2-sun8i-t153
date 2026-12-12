#!/bin/sh
set -eu

BOARD_DIR="$(dirname "$0")"

install -d -m 0755 "${TARGET_DIR}/boot/extlinux"
install -m 0644 "${BOARD_DIR}/extlinux.conf" "${TARGET_DIR}/boot/extlinux/extlinux.conf"

# Install reboot-reason helper and /sbin/reboot wrapper for "reboot efex" / "reboot fel"
TARGET_GCC="${HOST_DIR}/bin/arm-linux-gnueabihf-gcc"
install -d -m 0755 "${TARGET_DIR}/usr/sbin" "${TARGET_DIR}/sbin"
"${TARGET_GCC}" -O2 -Wall -Wextra -o "${TARGET_DIR}/usr/sbin/reboot-reason" "${BOARD_DIR}/reboot-reason.c"
rm -f "${TARGET_DIR}/sbin/reboot"
install -m 0755 "${BOARD_DIR}/reboot-wrapper.sh" "${TARGET_DIR}/sbin/reboot"
