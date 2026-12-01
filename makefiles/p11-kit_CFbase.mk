ifneq ($(PROCURSUS),1)
$(error Use the main Makefile)
endif

P11_CFBASE_VERSION   := 0.26.5

p11-kit_CFbase-setup: setup
	$(call DOWNLOAD_FILES,$(BUILD_SOURCE),https://github.com/p11-glue/p11-kit/releases/download/$(P11_CFBASE_VERSION)/p11-kit-$(P11_CFBASE_VERSION).tar.xz{$(comma).sig})
	$(call PGP_VERIFY,p11-kit-$(P11_CFBASE_VERSION).tar.xz)
	$(call EXTRACT_TAR,p11-kit-$(P11_CFBASE_VERSION).tar.xz,p11-kit-$(P11_CFBASE_VERSION),p11-kit)
	$(call DO_PATCH,p11-kit,p11-kit,-p1)

ifneq ($(wildcard $(BUILD_WORK)/p11-kit/.build_complete),)
p11-kit_CFbase:
	@echo "Using previously built p11-kit."
else
p11-kit_CFbase: p11-kit-setup gettext libtasn1 libffi
	cd $(BUILD_WORK)/p11-kit && autoreconf -fi
	sed -i.bk 's/-Wl,-framework -Wl,CoreServices//g' $(BUILD_WORK)/p11-kit/configure
	cd $(BUILD_WORK)/p11-kit && ./configure -C \
		$(DEFAULT_CONFIGURE_FLAGS) \
		--with-trust-paths=$(MEMO_PREFIX)/etc/ssl/certs/cacert.pem \
		--disable-static \
		--without-systemd \
		--enable-debug=no \
		--enable-nls
	+$(MAKE) -C $(BUILD_WORK)/p11-kit
	+$(MAKE) -C $(BUILD_WORK)/p11-kit install \
		DESTDIR=$(BUILD_STAGE)/p11-kit
	$(call AFTER_BUILD,copy)
endif

p11-kit_CFbase-package: DEB_P11_V     ?= $(P11_CFBASE_VERSION)
p11-kit_CFbase-package: p11-kit-stage
	# p11-kit.mk Package Structure
	rm -rf $(BUILD_DIST)/p11-kit{,-modules} $(BUILD_DIST)/libp11-kit{0,-dev}
	mkdir -p $(BUILD_DIST)/p11-kit/$(MEMO_PREFIX)$(MEMO_SUB_PREFIX)/share \
		$(BUILD_DIST)/p11-kit-modules/$(MEMO_PREFIX)$(MEMO_SUB_PREFIX)/lib \
		$(BUILD_DIST)/libp11-kit0/$(MEMO_PREFIX)$(MEMO_SUB_PREFIX)/lib \
		$(BUILD_DIST)/libp11-kit-dev/$(MEMO_PREFIX)$(MEMO_SUB_PREFIX)/{lib,share}

	# p11-kit.mk Prep p11-kit
	cp -a $(BUILD_STAGE)/p11-kit/$(MEMO_PREFIX)$(MEMO_SUB_PREFIX)/{bin,libexec} $(BUILD_DIST)/p11-kit/$(MEMO_PREFIX)$(MEMO_SUB_PREFIX)
	cp -a $(BUILD_STAGE)/p11-kit/$(MEMO_PREFIX)$(MEMO_SUB_PREFIX)/share/p11-kit $(BUILD_DIST)/p11-kit/$(MEMO_PREFIX)$(MEMO_SUB_PREFIX)/share

	# p11-kit.mk Prep p11-kit-modules
	cp -a $(BUILD_STAGE)/p11-kit/$(MEMO_PREFIX)$(MEMO_SUB_PREFIX)/lib/pkcs11 $(BUILD_DIST)/p11-kit-modules/$(MEMO_PREFIX)$(MEMO_SUB_PREFIX)/lib

	# p11-kit.mk Prep libp11-kit0
	cp -a $(BUILD_STAGE)/p11-kit/$(MEMO_PREFIX)$(MEMO_SUB_PREFIX)/lib/libp11-kit.0.dylib $(BUILD_DIST)/libp11-kit0/$(MEMO_PREFIX)$(MEMO_SUB_PREFIX)/lib
	cp -a $(BUILD_STAGE)/p11-kit/$(MEMO_PREFIX)/etc $(BUILD_DIST)/libp11-kit0/$(MEMO_PREFIX)

	# p11-kit.mk Prep libp11-kit-dev
	cp -a $(BUILD_STAGE)/p11-kit/$(MEMO_PREFIX)$(MEMO_SUB_PREFIX)/lib/!(libp11-kit.0.dylib|pkcs11) $(BUILD_DIST)/libp11-kit-dev/$(MEMO_PREFIX)$(MEMO_SUB_PREFIX)/lib
	cp -a $(BUILD_STAGE)/p11-kit/$(MEMO_PREFIX)$(MEMO_SUB_PREFIX)/include $(BUILD_DIST)/libp11-kit-dev/$(MEMO_PREFIX)$(MEMO_SUB_PREFIX)
	cp -a $(BUILD_STAGE)/p11-kit/$(MEMO_PREFIX)$(MEMO_SUB_PREFIX)/share/gtk-doc $(BUILD_DIST)/libp11-kit-dev/$(MEMO_PREFIX)$(MEMO_SUB_PREFIX)/share

	# p11-kit.mk Sign
	$(call SIGN,p11-kit,general.xml)
	$(call SIGN,p11-kit-modules,general.xml)
	$(call SIGN,libp11-kit0,general.xml)

	# p11-kit.mk Make .debs
	$(call PACK,p11-kit,DEB_P11_V)
	$(call PACK,p11-kit-modules,DEB_P11_V)
	$(call PACK,libp11-kit0,DEB_P11_V)
	$(call PACK,libp11-kit-dev,DEB_P11_V)

	# p11-kit.mk Build cleanup
	rm -rf $(BUILD_DIST)/p11-kit{,-modules} $(BUILD_DIST)/libp11-kit{0,-dev}

.PHONY: p11-kit_CFbase p11-kit_CFbase-package
