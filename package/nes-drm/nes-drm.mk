################################################################################
#
# nes-drm
#
################################################################################

NES_DRM_VERSION = 247e95cab61e4055bffac3f742c01699fe48968b
NES_DRM_SITE = $(call github,0b1000,nes-drm,$(NES_DRM_VERSION))
NES_DRM_FCEUMM_VERSION = 61d40c753596cea0895701c3a8d27c50714b21b3
NES_DRM_FCEUMM_TARBALL = libretro-fceumm-$(NES_DRM_FCEUMM_VERSION).tar.gz
NES_DRM_EXTRA_DOWNLOADS = \
	$(call github,libretro,libretro-fceumm,$(NES_DRM_FCEUMM_VERSION))/$(NES_DRM_FCEUMM_TARBALL)
NES_DRM_DEPENDENCIES = alsa-lib
NES_DRM_LICENSE = GPL-2.0
NES_DRM_LICENSE_FILES = libretro-fceumm/Copying

ifeq ($(BR2_cortex_a7),y)
NES_DRM_FCEUMM_PLAT = rpi2
else
NES_DRM_FCEUMM_PLAT = unix
endif

define NES_DRM_EXTRACT_FCEUMM
	mkdir -p $(@D)/libretro-fceumm
	$(call suitable-extractor,$(NES_DRM_FCEUMM_TARBALL)) \
		$(NES_DRM_DL_DIR)/$(NES_DRM_FCEUMM_TARBALL) | \
		$(TAR) --strip-components=1 -C $(@D)/libretro-fceumm $(TAR_OPTIONS) -
endef
NES_DRM_POST_EXTRACT_HOOKS += NES_DRM_EXTRACT_FCEUMM

define NES_DRM_BUILD_CMDS
	$(TARGET_MAKE_ENV) $(MAKE) -C $(@D) \
		CROSS_COMPILE="$(TARGET_CROSS)" \
		SYSROOT="$(STAGING_DIR)" \
		ARCH_FLAGS="$(TARGET_CFLAGS)" \
		FCEUMM_PLAT="$(NES_DRM_FCEUMM_PLAT)" \
		FCEUMM_DIR="$(@D)/libretro-fceumm" \
		JOBS="$(PARALLEL_JOBS)"
endef

define NES_DRM_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 $(@D)/nes_drm $(TARGET_DIR)/usr/bin/nes_drm
endef

$(eval $(generic-package))
