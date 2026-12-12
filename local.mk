# Local development overrides pointing directly to verified local git trees.
# Pass via BR2_PACKAGE_OVERRIDE_FILE=$(pwd)/mainline/br2-sun8i-t153-2025.02.20/local.mk.
# Omit BR2_PACKAGE_OVERRIDE_FILE to build reproducibly from upstream tarballs
# plus board/alientek/atk-dlt153s-nand/patches/{linux,uboot}/.

LINUX_OVERRIDE_SRCDIR = $(BR2_EXTERNAL_SUN8I_T153_PATH)/../linux-6.18.67
UBOOT_OVERRIDE_SRCDIR = $(BR2_EXTERNAL_SUN8I_T153_PATH)/../u-boot-2026.10
