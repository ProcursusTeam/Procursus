ifneq ($(PROCURSUS),1)
$(error Use the main Makefile)
endif

SUBPROJECTS         += jdupes
JDUPES_VERSION      := 1.31.3
LIBJODYCODE_VERSION := 4.3.1
DEB_JDUPES_V        ?= $(JDUPES_VERSION)

jdupes-setup: setup
	$(call GITHUB_ARCHIVE,jbruchon,jdupes,$(JDUPES_VERSION),v$(JDUPES_VERSION))
	$(call GITHUB_ARCHIVE,jbruchon,libjodycode,$(LIBJODYCODE_VERSION),v$(LIBJODYCODE_VERSION))
	$(call EXTRACT_TAR,jdupes-$(JDUPES_VERSION).tar.gz,jdupes-$(JDUPES_VERSION),jdupes/jdupes)
	$(call EXTRACT_TAR,libjodycode-$(LIBJODYCODE_VERSION).tar.gz,libjodycode-$(LIBJODYCODE_VERSION),jdupes/libjodycode)
	$(call DO_PATCH,jdupes,jdupes,-p1)

ifneq ($(wildcard $(BUILD_WORK)/jdupes/.build_complete),)
jdupes:
	@echo "Using previously built jdupes."
else
jdupes: jdupes-setup xxhash
	+$(MAKE) -C $(BUILD_WORK)/jdupes/libjodycode \
		CC="$(CC)" \
		AR="$(AR)" \
		UNAME_S=Darwin \
		UNAME_M=$(MEMO_ARCH) \
		PREFIX=$(MEMO_PREFIX)$(MEMO_SUB_PREFIX) \
		all
	+$(MAKE) -C $(BUILD_WORK)/jdupes/libjodycode install \
		PREFIX=$(MEMO_PREFIX)$(MEMO_SUB_PREFIX) \
		DESTDIR=$(BUILD_STAGE)/jdupes
	+$(MAKE) -C $(BUILD_WORK)/jdupes/jdupes \
		CC="$(CC)" \
		UNAME_S=Darwin \
		DARWINVER=0 \
		NOVERCHECK=1 \
		EXTERNAL_HASH_LIB=1 \
		PREFIX=$(MEMO_PREFIX)$(MEMO_SUB_PREFIX) \
		LDFLAGS_EXTRA="-lxxhash" \
		all
	+$(MAKE) -C $(BUILD_WORK)/jdupes/jdupes install \
		CC="$(CC)" \
		UNAME_S=Darwin \
		DARWINVER=0 \
		NOVERCHECK=1 \
		EXTERNAL_HASH_LIB=1 \
		PREFIX=$(MEMO_PREFIX)$(MEMO_SUB_PREFIX) \
		DESTDIR=$(BUILD_STAGE)/jdupes
	$(call AFTER_BUILD)
endif

jdupes-package: jdupes-stage
	# jdupes.mk Package Structure
	rm -rf $(BUILD_DIST)/jdupes

	# jdupes.mk Prep jdupes
	cp -a $(BUILD_STAGE)/jdupes $(BUILD_DIST)

	# jdupes.mk Sign
	$(call SIGN,jdupes,general.xml)

	# jdupes.mk Make .debs
	$(call PACK,jdupes,DEB_JDUPES_V)

	# jdupes.mk Build cleanup
	rm -rf $(BUILD_DIST)/jdupes

.PHONY: jdupes jdupes-package
