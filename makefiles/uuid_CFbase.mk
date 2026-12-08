ifneq ($(PROCURSUS),1)
$(error Use the main Makefile)
endif

UUID_CFbase_VERSION  := 1.6.2

uuid_CFbase-setup: setup file-setup libmd
	$(call DOWNLOAD_FILES,$(BUILD_SOURCE),http://deb.debian.org/debian/pool/main/o/ossp-uuid/ossp-uuid_$(UUID_CFbase_VERSION).orig.tar.gz)
	$(call EXTRACT_TAR,ossp-uuid_$(UUID_CFbase_VERSION).orig.tar.gz,uuid-$(shell echo $(UUID_CFbase_VERSION)),uuid)
	cp -a $(BUILD_WORK)/file/config.sub $(BUILD_WORK)/uuid
	sed -i 's/-c -s -m/-c -m/g' $(BUILD_WORK)/uuid/Makefile.in
	sed -i 's/uname/echo Darwin/g' $(BUILD_WORK)/uuid/configure.ac
	rm -f $(BUILD_WORK)/uuid/{ltmain.sh,configure,libtool.m4}
	cat /usr/share/aclocal/{libtool,ltoptions,ltsugar,ltversion,lt~obsolete}.m4 > $(BUILD_WORK)/uuid/libtool.m4 

ifneq ($(wildcard $(BUILD_WORK)/uuid/.build_complete),)
uuid_CFbase:
	@echo "Using previously built uuid."
else
uuid_CFbase: uuid-setup
	cd $(BUILD_WORK)/uuid && autoreconf -fi && ./configure -C \
		$(DEFAULT_CONFIGURE_FLAGS) \
		ac_cv_va_copy=C99 \
		CC="$(CC) $(CFLAGS)" \
		CXX="$(CXX) $(CXXFLAGS)"
	+$(MAKE) -C $(BUILD_WORK)/uuid
	+$(MAKE) -C $(BUILD_WORK)/uuid install \
		DESTDIR=$(BUILD_STAGE)/uuid
	$(call AFTER_BUILD,copy)
endif

uuid_CFbase-package:: DEB_UUID_V ?= $(UUID_CFbase_VERSION)-3
uuid_CFbase-package: uuid-stage
	# uuid.mk Package Structure
	rm -rf $(BUILD_DIST)/uuid $(BUILD_DIST)/libuuid{16,-dev}
	mkdir -p $(BUILD_DIST)/uuid/$(MEMO_PREFIX)$(MEMO_SUB_PREFIX)/{bin,share/man/man1} \
		$(BUILD_DIST)/libuuid-dev/$(MEMO_PREFIX)$(MEMO_SUB_PREFIX)/{bin,share/man/man1,lib} \
		$(BUILD_DIST)/libuuid16/$(MEMO_PREFIX)$(MEMO_SUB_PREFIX)/lib

	# uuid.mk Prep uuid
	cp -a $(BUILD_STAGE)/uuid/$(MEMO_PREFIX)$(MEMO_SUB_PREFIX)/bin/uuid $(BUILD_DIST)/uuid/$(MEMO_PREFIX)$(MEMO_SUB_PREFIX)/bin
	cp -a $(BUILD_STAGE)/uuid/$(MEMO_PREFIX)$(MEMO_SUB_PREFIX)/share/man/man1/uuid.1$(MEMO_MANPAGE_SUFFIX) $(BUILD_DIST)/uuid/$(MEMO_PREFIX)$(MEMO_SUB_PREFIX)/share/man/man1

	# uuid.mk Prep libuuid16
	cp -a $(BUILD_STAGE)/uuid/$(MEMO_PREFIX)$(MEMO_SUB_PREFIX)/lib/libuuid.16.dylib $(BUILD_DIST)/libuuid16/$(MEMO_PREFIX)$(MEMO_SUB_PREFIX)/lib

	# uuid.mk Prep libuuid-dev
	cp -a $(BUILD_STAGE)/uuid/$(MEMO_PREFIX)$(MEMO_SUB_PREFIX)/lib/!(libuuid.16.dylib) $(BUILD_DIST)/libuuid-dev/$(MEMO_PREFIX)$(MEMO_SUB_PREFIX)/lib
	cp -a $(BUILD_STAGE)/uuid/$(MEMO_PREFIX)$(MEMO_SUB_PREFIX)/share/man/man1/uuid-config.1$(MEMO_MANPAGE_SUFFIX) $(BUILD_DIST)/libuuid-dev/$(MEMO_PREFIX)$(MEMO_SUB_PREFIX)/share/man/man1
	cp -a $(BUILD_STAGE)/uuid/$(MEMO_PREFIX)$(MEMO_SUB_PREFIX)/bin/uuid-config $(BUILD_DIST)/libuuid-dev/$(MEMO_PREFIX)$(MEMO_SUB_PREFIX)/bin
	cp -a $(BUILD_STAGE)/uuid/$(MEMO_PREFIX)$(MEMO_SUB_PREFIX)/share/man/man3 $(BUILD_DIST)/libuuid-dev/$(MEMO_PREFIX)$(MEMO_SUB_PREFIX)/share/man
	cp -a $(BUILD_STAGE)/uuid/$(MEMO_PREFIX)$(MEMO_SUB_PREFIX)/include $(BUILD_DIST)/libuuid-dev/$(MEMO_PREFIX)$(MEMO_SUB_PREFIX)

	# uuid.mk Sign
	$(call SIGN,uuid,general.xml)
	$(call SIGN,libuuid16,general.xml)

	# uuid.mk Make .debs
	$(call PACK,uuid,DEB_UUID_V)
	$(call PACK,libuuid16,DEB_UUID_V)
	$(call PACK,libuuid-dev,DEB_UUID_V)

	# uuid.mk Build cleanup
	rm -rf $(BUILD_DIST)/uuid $(BUILD_DIST)/libuuid{16,-dev}

.PHONY: uuid_CFbase uuid_CFbase-package
