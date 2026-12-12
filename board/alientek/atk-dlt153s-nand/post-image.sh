#!/bin/sh
set -eu

BOARD_DIR="$(dirname "$0")"
GENIMAGE_CFG="${BOARD_DIR}/genimage.cfg"

cp -f "${BOARD_DIR}/kernel.its" "${BINARIES_DIR}/kernel.its"
"${HOST_DIR}/bin/mkimage" -f "${BINARIES_DIR}/kernel.its" "${BINARIES_DIR}/kernel.itb"
rm -f "${BINARIES_DIR}/kernel.its"

support/scripts/genimage.sh -c "${GENIMAGE_CFG}"
