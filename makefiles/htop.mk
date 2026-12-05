ifneq ($(PROCURSUS),1)
$(error Use the main Makefile)
endif

SUBPROJECTS  += htop
HTOP_COMMIT  := b9a2a6359967b918f427e6779ad78a1d83a761e2
HTOP_VERSION := 3.6.0~dev+$(shell echo $(HTOP_COMMIT) | cut -c -7)
DEB_HTOP_V   ?= $(HTOP_VERSION)

htop-setup: setup
	$(call GITHUB_ARCHIVE,htop-dev,htop,$(HTOP_COMMIT),$(HTOP_COMMIT))
	$(call EXTRACT_TAR,htop-$(HTOP_COMMIT).tar.gz,htop-$(HTOP_COMMIT),htop)
	$(call DO_PATCH,htop,htop,-p1)

ifneq ($(wildcard $(BUILD_WORK)/htop/.build_complete),)
htop:
	@echo "Using previously built htop."
else
htop: htop-setup ncurses
	cd $(BUILD_WORK)/htop && autoreconf -fi
	cd $(BUILD_WORK)/htop && ./configure \
		$(DEFAULT_CONFIGURE_FLAGS) \
		--disable-static \
		--disable-affinity \
		--without-libunwind \
		ac_cv_lib_ncursesw_addnwstr=yes \
		ac_cv_have_decl_kIOMainPortDefault=no \
		ac_cv_have_decl_IOMainPort=no
	+$(MAKE) -C $(BUILD_WORK)/htop install \
		DESTDIR="$(BUILD_STAGE)/htop"
	rm -rf $(BUILD_STAGE)/htop/$(MEMO_PREFIX)$(MEMO_SUB_PREFIX)/share/{applications,pixmaps}
	$(call AFTER_BUILD)
endif

htop-package: htop-stage
	# htop.mk Package Structure
	rm -rf $(BUILD_DIST)/htop

	# htop.mk Prep htop
	cp -a $(BUILD_STAGE)/htop $(BUILD_DIST)

	# htop.mk Sign
	$(call SIGN,htop,general.xml)

	# htop.mk Make .debs
	$(call PACK,htop,DEB_HTOP_V)

	# htop.mk Build cleanup
	rm -rf $(BUILD_DIST)/htop

.PHONY: htop htop-package
