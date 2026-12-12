#!/bin/sh
set -eu

BOARD_DIR="$(dirname "$0")"
GENIMAGE_CFG="${BOARD_DIR}/genimage.cfg"

support/scripts/genimage.sh -c "${GENIMAGE_CFG}"
