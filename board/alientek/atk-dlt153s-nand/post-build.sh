#!/bin/sh
set -eu

BOARD_DIR="$(dirname "$0")"

install -d -m 0755 "${TARGET_DIR}/boot/extlinux"
install -m 0644 "${BOARD_DIR}/extlinux.conf" "${TARGET_DIR}/boot/extlinux/extlinux.conf"
