ifneq ($(PROCURSUS),1)
$(error Use the main Makefile)
endif

SUBPROJECTS     += texinfo
TEXINFO_VERSION := 7.3
DEB_TEXINFO_V   ?= $(TEXINFO_VERSION)

## This is super broken, someone should fix it
## 2026-12-13: This only works if the compiler (Xcode) used to compile perl exists on this machine

texinfo-setup: setup
	$(call DOWNLOAD_FILES,$(BUILD_SOURCE),https://ftp.gnu.org/gnu/texinfo/texinfo-$(TEXINFO_VERSION).tar.xz{$(comma).sig})
	$(call PGP_VERIFY,texinfo-$(TEXINFO_VERSION).tar.xz)
	$(call EXTRACT_TAR,texinfo-$(TEXINFO_VERSION).tar.xz,texinfo-$(TEXINFO_VERSION),texinfo)

ifneq ($(wildcard $(BUILD_WORK)/texinfo/.build_complete),)
texinfo:
	@echo "Using previously built texinfo."
else
texinfo: texinfo-setup
	cd $(BUILD_WORK)/texinfo && ./configure -C \
		$(DEFAULT_CONFIGURE_FLAGS) \
		PERL_EXT_CFLAGS="$(CFLAGS)" \
		PERL_EXT_CPPFLAGS="$(CPPFLAGS)" \
		PERL_EXT_LDFLAGS="$(LDFLAGS)" \
		PERL_EXT_CC="$(CC)"
	+$(MAKE) -C $(BUILD_WORK)/texinfo
	+$(MAKE) -C $(BUILD_WORK)/texinfo install \
		DESTDIR=$(BUILD_STAGE)/texinfo
	$(call AFTER_BUILD)
endif

texinfo-package: texinfo-stage
	# texinfo.mk Package Structure
	rm -rf $(BUILD_DIST)/texinfo

	# texinfo.mk Prep texinfo
	cp -a $(BUILD_STAGE)/texinfo $(BUILD_DIST)

	# texinfo.mk Sign
	$(call SIGN,texinfo,general.xml)

	# texinfo.mk Make .debs
	$(call PACK,texinfo,DEB_TEXINFO_V)

	# texinfo.mk Build cleanup
	rm -rf $(BUILD_DIST)/texinfo

.PHONY: texinfo texinfo-package
