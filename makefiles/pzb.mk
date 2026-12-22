ifneq ($(PROCURSUS),1)
$(error Use the main Makefile)
endif

SUBPROJECTS += pzb
PZB_VERSION := 48
PZB_COMMIT  := 611a3dfa2c84281c32b947a739fb77f44408b8ac
DEB_PZB_V   ?= $(PZB_VERSION)

pzb-setup: setup
	$(call GITHUB_ARCHIVE,tihmstar,partialZipBrowser,$(PZB_VERSION),$(PZB_VERSION))
	$(call EXTRACT_TAR,partialZipBrowser-$(PZB_VERSION).tar.gz,partialZipBrowser-$(PZB_VERSION),pzb)
	sed -i 's/git rev\-list \-\-count HEAD/printf ${PZB_VERSION}/g' $(BUILD_WORK)/pzb/configure.ac
	sed -i 's/git rev\-parse HEAD/printf ${PZB_COMMIT}/g' $(BUILD_WORK)/pzb/configure.ac

ifneq ($(wildcard $(BUILD_WORK)/pzb/.build_complete),)
pzb:
	@echo "Using previously built pzb."
else
pzb: pzb-setup libfragmentzip
	cd $(BUILD_WORK)/pzb && ./autogen.sh \
		$(DEFAULT_CONFIGURE_FLAGS)
	+$(MAKE) -C $(BUILD_WORK)/pzb
	+$(MAKE) -C $(BUILD_WORK)/pzb install \
		DESTDIR="$(BUILD_STAGE)/pzb"
	$(call AFTER_BUILD)
endif

pzb-package: pzb-stage
	# pzb.mk Package Structure
	rm -rf $(BUILD_DIST)/pzb

	# pzb.mk Prep pzb
	cp -a $(BUILD_STAGE)/pzb $(BUILD_DIST)

	# pzb.mk Sign
	$(call SIGN,pzb,general.xml)

	# pzb.mk Make .debs
	$(call PACK,pzb,DEB_PZB_V)

	# pzb.mk Build cleanup
	rm -rf $(BUILD_DIST)/pzb

.PHONY: pzb pzb-package
