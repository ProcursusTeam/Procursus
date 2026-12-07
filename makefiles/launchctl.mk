ifneq ($(PROCURSUS),1)
$(error Use the main Makefile)
endif

ifneq ($(MINIMAL_STRAP),1)
STRAPPROJECTS     += launchctl
endif
LAUNCHCTL_VERSION := 1.2.0-1
DEB_LAUNCHCTL_V   ?= 1:$(LAUNCHCTL_VERSION)

launchctl-setup: setup
	$(call GITHUB_ARCHIVE,tihmstar,launchctl,$(LAUNCHCTL_VERSION),v$(LAUNCHCTL_VERSION))
	$(call EXTRACT_TAR,launchctl-$(LAUNCHCTL_VERSION).tar.gz,launchctl-$(LAUNCHCTL_VERSION),launchctl)
ifeq (,$(findstring bridge,$(MEMO_TARGET)))
	echo $(BUILD_WORK)/launchctl
	grep -or " bridgeOS [0-9]\+\.[0-9]," $(BUILD_WORK)/launchctl | while read m; \
		do f=$$(echo $$m | cut -d ':' -f1); \
		w=$$(echo $$m | cut -d ' ' -f2-); \
		sed -i "s/$${w}//g" $$f;\
		done
endif
	sed -i 's/git rev\-list \-\-count HEAD/printf ${LAUNCHCTL_VERSION}/g' $(BUILD_WORK)/launchctl/configure.ac

ifneq ($(wildcard $(BUILD_WORK)/launchctl/.build_complete),)
launchctl:
	@echo "Using previously built launchctl."
else
launchctl: launchctl-setup
	mkdir -p $(BUILD_STAGE)/launchctl/{$(MEMO_PREFIX)$(MEMO_SUB_PREFIX)/{bin,share/man/man{1,5,8}},$(MEMO_PREFIX)/bin}
	cd $(BUILD_WORK)/launchctl && ./autogen.sh \
		$(DEFAULT_CONFIGURE_FLAGS)
	+$(MAKE) -C $(BUILD_WORK)/launchctl
	+$(MAKE) -C $(BUILD_WORK)/launchctl install \
		PREFIX="$(MEMO_PREFIX)$(MEMO_SUB_PREFIX)" \
		DESTDIR="$(BUILD_STAGE)/launchctl"
ifneq ($(MEMO_SUB_PREFIX),)
	$(LN_S) $(MEMO_PREFIX)$(MEMO_SUB_PREFIX)/bin/launchctl $(BUILD_STAGE)/launchctl/$(MEMO_PREFIX)/bin/launchctl
endif
	$(INSTALL) -m644 $(BUILD_MISC)/launchctl/launchctl.1 $(BUILD_STAGE)/launchctl/$(MEMO_PREFIX)$(MEMO_SUB_PREFIX)/share/man/man1/
	$(INSTALL) -m644 $(BUILD_MISC)/launchctl/launchd.plist.5 $(BUILD_STAGE)/launchctl/$(MEMO_PREFIX)$(MEMO_SUB_PREFIX)/share/man/man5/
	$(INSTALL) -m644 $(BUILD_MISC)/launchctl/launchd.8 $(BUILD_STAGE)/launchctl/$(MEMO_PREFIX)$(MEMO_SUB_PREFIX)/share/man/man8/
	$(call AFTER_BUILD)
endif

launchctl-package: launchctl-stage
	# launchctl.mk Package Structure
	rm -rf $(BUILD_DIST)/launchctl

	# launchctl.mk Prep launchctl
	cp -a $(BUILD_STAGE)/launchctl $(BUILD_DIST)/

	# launchctl.mk Sign launchctl
	$(call SIGN,launchctl,launchctl.xml)

	# launchctl.mk Make .debs
	$(call PACK,launchctl,DEB_LAUNCHCTL_V)

	# launchctl.mk Build cleanup
	rm -rf $(BUILD_DIST)/launchctl

.PHONY: launchctl launchctl-package
