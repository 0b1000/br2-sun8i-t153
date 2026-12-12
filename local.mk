# Local development overrides pointing directly to verified local git trees.
# Pass via BR2_PACKAGE_OVERRIDE_FILE=$(pwd)/br2-sun8i-t153/local.mk.
# Omit BR2_PACKAGE_OVERRIDE_FILE to build reproducibly from upstream tarballs
# plus board/alientek/atk-dlt153s-nand/patches/{linux,uboot}/.

LINUX_OVERRIDE_SRCDIR = /home/citrus/t153/ATK-DLT153S-SDK/kernel/linux-6.18.67
UBOOT_OVERRIDE_SRCDIR = /home/citrus/t153/ATK-DLT153S-SDK/u-boot-mainline
