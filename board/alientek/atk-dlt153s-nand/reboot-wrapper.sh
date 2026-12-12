#!/bin/sh
set -eu
# Wrapper around BusyBox reboot supporting reboot-mode arguments (e.g. "reboot efex" / "reboot fel").
if [ "$#" -ge 1 ]; then
	case "$1" in
	-*)
		;;
	*)
		sync
		exec /usr/sbin/reboot-reason "$1"
		;;
	esac
fi
exec /bin/busybox reboot "$@"
