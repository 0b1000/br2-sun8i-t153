# Local development overrides pointing directly to verified local git trees.
# Pass via BR2_PACKAGE_OVERRIDE_FILE=<br2-ext>/local.mk.
# Omit BR2_PACKAGE_OVERRIDE_FILE to build reproducibly from upstream tarballs
# plus board/alientek/atk-dlt153s/patches/{linux,uboot}/.

LINUX_OVERRIDE_SRCDIR ?= $(BR2_EXTERNAL_SUN8I_T153_PATH)/../../src/linux
UBOOT_OVERRIDE_SRCDIR ?= $(BR2_EXTERNAL_SUN8I_T153_PATH)/../../src/u-boot
