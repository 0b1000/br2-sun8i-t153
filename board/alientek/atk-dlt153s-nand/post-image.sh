#!/bin/sh
set -eu

BOARD_DIR="$(dirname "$0")"
GENIMAGE_CFG="${BOARD_DIR}/genimage.cfg"

trap 'rm -f "${BINARIES_DIR}/kernel.its"' EXIT
cp -f "${BOARD_DIR}/kernel.its" "${BINARIES_DIR}/kernel.its"
"${HOST_DIR}/bin/mkimage" -f "${BINARIES_DIR}/kernel.its" "${BINARIES_DIR}/kernel.itb"

support/scripts/genimage.sh -c "${GENIMAGE_CFG}"
