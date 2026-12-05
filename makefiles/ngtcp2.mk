ifneq ($(PROCURSUS),1)
$(error Use the main Makefile)
endif

SUBPROJECTS    += ngtcp2
NGTCP2_VERSION := 1.25.0
DEB_NGTCP2_V   ?= $(NGTCP2_VERSION)

ngtcp2-setup: setup
	$(call GITHUB_ARCHIVE,ngtcp2,ngtcp2,$(NGTCP2_VERSION),v$(NGTCP2_VERSION))
	$(call EXTRACT_TAR,ngtcp2-$(NGTCP2_VERSION).tar.gz,ngtcp2-$(NGTCP2_VERSION),ngtcp2)
	sed -i '1i #define\ __APPLE_USE_RFC_3542\ 1' $(BUILD_WORK)/ngtcp2/examples/shared.cc
	sed -i '1i #define\ __APPLE_USE_RFC_3542\ 1' $(BUILD_WORK)/ngtcp2/examples/server.cc

ifneq ($(wildcard $(BUILD_WORK)/ngtcp2/.build_complete),)
ngtcp2:
	@echo "Using previously built ngtcp2."
else
ngtcp2: ngtcp2-setup gnutls openssl nghttp3 libev
	cd $(BUILD_WORK)/ngtcp2 && autoreconf -fi
	cd $(BUILD_WORK)/ngtcp2 && ./configure -C \
		$(DEFAULT_CONFIGURE_FLAGS) \
		--with-gnutls \
		--with-openssl \
		--with-libnghttp3 \
		--with-libev \
		--without-jemalloc
	+$(MAKE) -C $(BUILD_WORK)/ngtcp2
	+$(MAKE) -C $(BUILD_WORK)/ngtcp2 install \
		DESTDIR="$(BUILD_STAGE)/ngtcp2"
	mkdir -p $(BUILD_STAGE)/ngtcp2/$(MEMO_PREFIX)$(MEMO_SUB_PREFIX)/{,s}bin
	cp $(BUILD_WORK)/ngtcp2/examples/.libs/gtlsserver $(BUILD_STAGE)/ngtcp2/$(MEMO_PREFIX)$(MEMO_SUB_PREFIX)/sbin
	cp $(BUILD_WORK)/ngtcp2/examples/.libs/gtlsclient $(BUILD_STAGE)/ngtcp2/$(MEMO_PREFIX)$(MEMO_SUB_PREFIX)/bin
	$(call AFTER_BUILD,copy)
endif

ngtcp2-package: ngtcp2-stage
	# ngtcp2.mk Package Structure
	rm -rf $(BUILD_DIST)/libngtcp2-{crypto-gnutls8,crypto-ossl0,16,{crypto-gnutls-,crypto-ossl-,}dev} $(BUILD_DIST)/ngtcp2-{client,server}
	mkdir -p $(BUILD_DIST)/libngtcp2-{crypto-gnutls8,crypto-ossl0,16,{crypto-gnutls-,crypto-ossl-,}dev}/$(MEMO_PREFIX)$(MEMO_SUB_PREFIX)/lib \
		$(BUILD_DIST)/libngtcp2-{crypto-gnutls-,crypto-ossl-,}dev/$(MEMO_PREFIX)$(MEMO_SUB_PREFIX)/{include/ngtcp2,lib/pkgconfig} \
		$(BUILD_DIST)/ngtcp2-{client,server}/$(MEMO_PREFIX)$(MEMO_SUB_PREFIX)

	# ngtcp2.mk Prep libngtcp2-16
	cp -a $(BUILD_STAGE)/ngtcp2/$(MEMO_PREFIX)$(MEMO_SUB_PREFIX)/lib/libngtcp2.16.dylib $(BUILD_DIST)/libngtcp2-16/$(MEMO_PREFIX)$(MEMO_SUB_PREFIX)/lib
	$(I_N_T) -add_rpath $(MEMO_PREFIX)$(MEMO_SUB_PREFIX)/lib $(BUILD_DIST)/libngtcp2-16/$(MEMO_PREFIX)$(MEMO_SUB_PREFIX)/lib/libngtcp2.16*.dylib || true

	# ngtcp2.mk Prep libngtcp2-crypto-gnutls8
	cp -a $(BUILD_STAGE)/ngtcp2/$(MEMO_PREFIX)$(MEMO_SUB_PREFIX)/lib/libngtcp2_crypto_gnutls.8.dylib $(BUILD_DIST)/libngtcp2-crypto-gnutls8/$(MEMO_PREFIX)$(MEMO_SUB_PREFIX)/lib
	$(I_N_T) -change @rpath/libgnutls.30.dylib $(MEMO_PREFIX)$(MEMO_SUB_PREFIX)/lib/libgnutls.30.dylib $(BUILD_DIST)/libngtcp2-crypto-gnutls8/$(MEMO_PREFIX)$(MEMO_SUB_PREFIX)/lib/libngtcp2_crypto_gnutls.8*.dylib || true
	$(I_N_T) -add_rpath $(MEMO_PREFIX)$(MEMO_SUB_PREFIX)/lib $(BUILD_DIST)/libngtcp2-crypto-gnutls8/$(MEMO_PREFIX)$(MEMO_SUB_PREFIX)/lib/libngtcp2_crypto_gnutls.8*.dylib || true

	# ngtcp2.mk Prep libngtcp2-crypto-ossl0
	cp -a $(BUILD_STAGE)/ngtcp2/$(MEMO_PREFIX)$(MEMO_SUB_PREFIX)/lib/libngtcp2_crypto_ossl.0.dylib $(BUILD_DIST)/libngtcp2-crypto-ossl0/$(MEMO_PREFIX)$(MEMO_SUB_PREFIX)/lib
	$(I_N_T) -add_rpath $(MEMO_PREFIX)$(MEMO_SUB_PREFIX)/lib $(BUILD_DIST)/libngtcp2-crypto-ossl0/$(MEMO_PREFIX)$(MEMO_SUB_PREFIX)/lib/libngtcp2_crypto_ossl.0*.dylib || true

	# ngtcp2.mk Prep libngtcp2-dev
	cp -a $(BUILD_STAGE)/ngtcp2/$(MEMO_PREFIX)$(MEMO_SUB_PREFIX)/lib/libngtcp2.{dylib,a} $(BUILD_DIST)/libngtcp2-dev/$(MEMO_PREFIX)$(MEMO_SUB_PREFIX)/lib
	cp -a $(BUILD_STAGE)/ngtcp2/$(MEMO_PREFIX)$(MEMO_SUB_PREFIX)/lib/pkgconfig/libngtcp2.pc $(BUILD_DIST)/libngtcp2-dev/$(MEMO_PREFIX)$(MEMO_SUB_PREFIX)/lib/pkgconfig/
	cp -a $(BUILD_STAGE)/ngtcp2/$(MEMO_PREFIX)$(MEMO_SUB_PREFIX)/include/ngtcp2/{ngtcp2,version}.h $(BUILD_DIST)/libngtcp2-dev/$(MEMO_PREFIX)$(MEMO_SUB_PREFIX)/include/ngtcp2/

	# ngtcp2.mk Prep libngtcp2-crypto-gnutls-dev
	cp -a $(BUILD_STAGE)/ngtcp2/$(MEMO_PREFIX)$(MEMO_SUB_PREFIX)/lib/libngtcp2_crypto_gnutls.{dylib,a} $(BUILD_DIST)/libngtcp2-crypto-gnutls-dev/$(MEMO_PREFIX)$(MEMO_SUB_PREFIX)/lib
	cp -a $(BUILD_STAGE)/ngtcp2/$(MEMO_PREFIX)$(MEMO_SUB_PREFIX)/include/ngtcp2/ngtcp2_crypto{,_gnutls}.h $(BUILD_DIST)/libngtcp2-crypto-gnutls-dev/$(MEMO_PREFIX)$(MEMO_SUB_PREFIX)/include/ngtcp2/
	cp -a $(BUILD_STAGE)/ngtcp2/$(MEMO_PREFIX)$(MEMO_SUB_PREFIX)/lib/pkgconfig/libngtcp2_crypto_gnutls.pc $(BUILD_DIST)/libngtcp2-crypto-gnutls-dev/$(MEMO_PREFIX)$(MEMO_SUB_PREFIX)/lib/pkgconfig/

	# ngtcp2.mk Prep libngtcp2-crypto-ossl-dev
	cp -a $(BUILD_STAGE)/ngtcp2/$(MEMO_PREFIX)$(MEMO_SUB_PREFIX)/lib/libngtcp2_crypto_ossl.{dylib,a} $(BUILD_DIST)/libngtcp2-crypto-ossl-dev/$(MEMO_PREFIX)$(MEMO_SUB_PREFIX)/lib
	cp -a $(BUILD_STAGE)/ngtcp2/$(MEMO_PREFIX)$(MEMO_SUB_PREFIX)/include/ngtcp2/ngtcp2_crypto_ossl.h $(BUILD_DIST)/libngtcp2-crypto-ossl-dev/$(MEMO_PREFIX)$(MEMO_SUB_PREFIX)/include/ngtcp2/
	cp -a $(BUILD_STAGE)/ngtcp2/$(MEMO_PREFIX)$(MEMO_SUB_PREFIX)/lib/pkgconfig/libngtcp2_crypto_ossl.pc $(BUILD_DIST)/libngtcp2-crypto-ossl-dev/$(MEMO_PREFIX)$(MEMO_SUB_PREFIX)/lib/pkgconfig/

	# ngtcp2.mk Prep ngtcp2-server
	cp -a $(BUILD_STAGE)/ngtcp2/$(MEMO_PREFIX)$(MEMO_SUB_PREFIX)/sbin $(BUILD_DIST)/ngtcp2-server/$(MEMO_PREFIX)$(MEMO_SUB_PREFIX)

	# nghttp2.mk Prep ngtcp2-client
	cp -a $(BUILD_STAGE)/ngtcp2/$(MEMO_PREFIX)$(MEMO_SUB_PREFIX)/bin $(BUILD_DIST)/ngtcp2-client/$(MEMO_PREFIX)$(MEMO_SUB_PREFIX)

	# ngtcp2.mk Sign
	$(call SIGN,libngtcp2-16,general.xml)
	$(call SIGN,libngtcp2-crypto-gnutls8,general.xml)
	$(call SIGN,libngtcp2-crypto-ossl0,general.xml)
	$(call SIGN,ngtcp2-client,general.xml)
	$(call SIGN,ngtcp2-server,general.xml)

	# ngtcp2.mk Make .debs
	$(call PACK,libngtcp2-16,DEB_NGTCP2_V)
	$(call PACK,libngtcp2-dev,DEB_NGTCP2_V)
	$(call PACK,libngtcp2-crypto-gnutls8,DEB_NGTCP2_V)
	$(call PACK,libngtcp2-crypto-gnutls-dev,DEB_NGTCP2_V)
	$(call PACK,libngtcp2-crypto-ossl0,DEB_NGTCP2_V)
	$(call PACK,libngtcp2-crypto-ossl-dev,DEB_NGTCP2_V)
	$(call PACK,ngtcp2-client,DEB_NGTCP2_V)
	$(call PACK,ngtcp2-server,DEB_NGTCP2_V)

	# ngtcp2.mk Build cleanup
	rm -rf $(BUILD_DIST)/libngtcp2-{crypto-gnutls8,crypto-ossl0,16,{crypto-gnutls-,crypto-ossl-,}dev} $(BUILD_DIST)/ngtcp2-{client,server}

.PHONY: ngtcp2 ngtcp2-package
