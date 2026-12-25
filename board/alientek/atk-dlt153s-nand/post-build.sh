#!/bin/sh
set -eu

BOARD_DIR="$(dirname "$0")"

install -d -m 0755 "${TARGET_DIR}/boot/extlinux"
install -m 0644 "${BOARD_DIR}/extlinux.conf" "${TARGET_DIR}/boot/extlinux/extlinux.conf"

# Install reboot-reason helper and /sbin/reboot wrapper for "reboot efex" / "reboot fel"
TARGET_CROSS="${TARGET_CROSS:-${2:-}}"
if [ -z "${TARGET_CROSS}" ]; then
	gcc_match=""
	gcc_count=0
	for f in "${HOST_DIR}"/bin/*-linux-*-gcc; do
		if [ -x "$f" ]; then
			gcc_match="$f"
			gcc_count=$((gcc_count + 1))
		fi
	done
	if [ "${gcc_count}" -ne 1 ]; then
		echo "ERROR: expected exactly 1 target gcc matching ${HOST_DIR}/bin/*-linux-*-gcc, found ${gcc_count}" >&2
		exit 1
	fi
	TARGET_CROSS="${gcc_match%gcc}"
fi
TARGET_GCC="${TARGET_CROSS}gcc"
if [ ! -x "${TARGET_GCC}" ]; then
	echo "ERROR: target compiler not executable: ${TARGET_GCC}" >&2
	exit 1
fi
TARGET_STRIP="${TARGET_CROSS}strip"
install -d -m 0755 "${TARGET_DIR}/usr/sbin" "${TARGET_DIR}/sbin"
"${TARGET_GCC}" -O2 -Wall -Wextra -o "${TARGET_DIR}/usr/sbin/reboot-reason" "${BOARD_DIR}/reboot-reason.c"
"${TARGET_STRIP}" "${TARGET_DIR}/usr/sbin/reboot-reason"
rm -f "${TARGET_DIR}/sbin/reboot"
install -m 0755 "${BOARD_DIR}/reboot-wrapper.sh" "${TARGET_DIR}/sbin/reboot"

# Bundle Zephyr E907 firmware if built (or explicitly specified via BR2_SUN8I_T153_E907_FW)
if [ -n "${BR2_SUN8I_T153_E907_FW:-}" ]; then
	if [ ! -f "${BR2_SUN8I_T153_E907_FW}" ]; then
		echo "ERROR: BR2_SUN8I_T153_E907_FW not found: ${BR2_SUN8I_T153_E907_FW}" >&2
		exit 1
	fi
	install -D -m 0644 "${BR2_SUN8I_T153_E907_FW}" "${TARGET_DIR}/lib/firmware/amp_rv0.bin"
	echo "post-build: installed E907 firmware from ${BR2_SUN8I_T153_E907_FW}"
else
	E907_FW="${BOARD_DIR}/../../../../out/amp_rv0.bin"
	if [ -f "${E907_FW}" ]; then
		install -D -m 0644 "${E907_FW}" "${TARGET_DIR}/lib/firmware/amp_rv0.bin"
		echo "post-build: installed E907 firmware from ${E907_FW}"
	else
		echo "post-build: note: ${E907_FW} not found; skipping /lib/firmware/amp_rv0.bin" >&2
	fi
fi

# 1-PEB seed image placed in PEB 2 (<64) so UBI Fastmap gets an anchor PEB on first boot
dd if=/dev/zero of="${BINARIES_DIR}/fm_seed.bin" bs=4096 count=1 status=none
