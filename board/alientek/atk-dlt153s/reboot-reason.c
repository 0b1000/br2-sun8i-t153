// SPDX-License-Identifier: GPL-2.0-or-later
/*
 * Minimal reboot-reason helper for BusyBox systems.
 * Invokes LINUX_REBOOT_CMD_RESTART2 with the requested mode string
 * (e.g. "efex" or "fel") so kernel nvmem-reboot-mode writes the
 * BROM FEL magic to RTC GP_DATA[2] before watchdog reset.
 */

#include <errno.h>
#include <linux/reboot.h>
#include <stdio.h>
#include <string.h>
#include <sys/syscall.h>
#include <unistd.h>

int main(int argc, char *argv[])
{
	const char *arg;

	if (argc < 2 || !argv[1][0]) {
		fprintf(stderr, "Usage: %s <mode>\n", argv[0]);
		return 1;
	}

	arg = argv[1];
	sync();

	if (syscall(SYS_reboot, LINUX_REBOOT_MAGIC1, LINUX_REBOOT_MAGIC2,
		    LINUX_REBOOT_CMD_RESTART2, arg) < 0) {
		fprintf(stderr, "reboot(%s) failed: %s\n",
			arg, strerror(errno));
		return 1;
	}

	return 0;
}
