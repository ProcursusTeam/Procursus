ifneq ($(PROCURSUS),1)
$(error Use the main Makefile)
endif

SUBPROJECTS     += libxml2
LIBXML2_VERSION := 2.15.4
DEB_LIBXML2_V   ?= $(LIBXML2_VERSION)

### Provided by macOS/iOS and only used for tools. Try not to link anything to this.

### 2026-12-13: This is now substantially different from iOS's libxml2.9, may need
### to reevaluate whether we want to link things to this library like what we do
### with liblzma

libxml2-setup: setup
	$(call DOWNLOAD_FILES,$(BUILD_SOURCE),https://download.gnome.org/sources/libxml2/$(shell echo $(LIBXML2_VERSION) | cut -d. -f-2)/libxml2-$(LIBXML2_VERSION).tar.xz)
	$(call EXTRACT_TAR,libxml2-$(LIBXML2_VERSION).tar.xz,libxml2-$(LIBXML2_VERSION),libxml2)
	mkdir -p $(BUILD_WORK)/libxml2/python

ifneq ($(wildcard $(BUILD_WORK)/libxml2/.build_complete),)
libxml2:
	@echo "Using previously built libxml2."
else
libxml2: libxml2-setup xz ncurses readline icu4c python3
	cd $(BUILD_WORK)/libxml2/python && cmake .. \
		$(DEFAULT_CMAKE_FLAGS) \
		-DCMAKE_INSTALL_NAME_DIR="$(MEMO_PREFIX)$(MEMO_SUB_PREFIX)$(MEMO_ALT_PREFIX)/lib" \
		-DCMAKE_INSTALL_PREFIX="$(BUILD_STAGE)/libxml2/$(MEMO_PREFIX)$(MEMO_SUB_PREFIX)" \
		-DCMAKE_LIBRARY_OUTPUT_DIRECTORY="$(BUILD_STAGE)/libxml2/$(MEMO_PREFIX)$(MEMO_SUB_PREFIX)$(MEMO_ALT_PREFIX)/lib" \
		-DLIBXML2_WITH_DOCS=ON \
		-DLIBXML2_WITH_ICONV=ON \
		-DLIBXML2_WITH_ICU=ON \
		-DLIBXML2_WITH_ISO8859X=OFF \
		-DLIBXML2_WITH_PYTHON=OFF \
		-DLIBXML2_WITH_TESTS=OFF \
		-DLIBXML2_WITH_TLS=ON \
		-DLIBXML2_WITH_PYTHON=ON \
		-DLIBXML2_PYTHON_INSTALL_DIR="$(BUILD_WORK)/libxml2/.Trash/python"
	sed -i "s|includes_dir =|includes_dir  = ['$(BUILD_STAGE)/libxml2/$(MEMO_PREFIX)$(MEMO_SUB_PREFIX)/include'];trollstore_3_dir =|" $(BUILD_WORK)/libxml2/python/setup.py
	+$(MAKE) -C $(BUILD_WORK)/libxml2/python
	+$(MAKE) -C $(BUILD_WORK)/libxml2/python install
	cd $(BUILD_WORK)/libxml2/python && \
	$(DEFAULT_SETUP_PY_ENV) LDFLAGS="$(LDFLAGS) -L$(BUILD_STAGE)/libxml2/$(MEMO_PREFIX)$(MEMO_SUB_PREFIX)$(MEMO_ALT_PREFIX)/lib" python3 ./setup.py \
		build \
		--executable="$(MEMO_PREFIX)$(MEMO_SUB_PREFIX)/bin/python3" \
		install \
		--prefix="$(MEMO_PREFIX)$(MEMO_SUB_PREFIX)" \
		--root="$(BUILD_STAGE)/libxml2" \
		--install-layout=deb
	find $(BUILD_STAGE)/libxml2 -name __pycache__ -prune -exec rm -rf {} \;
	$(call AFTER_BUILD)
endif

libxml2-package: libxml2-stage
	# libxml2.mk Package Structure
	rm -rf $(BUILD_DIST)/{python3-,}libxml2{-16,-dev,-utils}
	mkdir -p $(BUILD_DIST)/libxml2-16/$(MEMO_PREFIX)$(MEMO_SUB_PREFIX)$(MEMO_ALT_PREFIX)/lib \
		$(BUILD_DIST)/libxml2-dev/$(MEMO_PREFIX)$(MEMO_SUB_PREFIX)/{bin,$(MEMO_ALT_PREFIX)/lib,share/man/man1} \
		$(BUILD_DIST)/libxml2-utils/$(MEMO_PREFIX)$(MEMO_SUB_PREFIX)/{bin,share/man/man1} \
		$(BUILD_DIST)/python3-libxml2/$(MEMO_PREFIX)$(MEMO_SUB_PREFIX)/lib

	# libxml2.mk Prep libxml2-16
	cp -a $(BUILD_STAGE)/libxml2/$(MEMO_PREFIX)$(MEMO_SUB_PREFIX)$(MEMO_ALT_PREFIX)/lib/libxml2.16*.dylib $(BUILD_DIST)/libxml2-16/$(MEMO_PREFIX)$(MEMO_SUB_PREFIX)$(MEMO_ALT_PREFIX)/lib

	# libxml2.mk Prep libxml2-utils
	cp -a $(BUILD_STAGE)/libxml2/$(MEMO_PREFIX)$(MEMO_SUB_PREFIX)/bin/!(xml2-config) $(BUILD_DIST)/libxml2-utils/$(MEMO_PREFIX)$(MEMO_SUB_PREFIX)/bin
	cp -a $(BUILD_STAGE)/libxml2/$(MEMO_PREFIX)$(MEMO_SUB_PREFIX)/share/man/man1/!(xml2-config.1$(MEMO_MANPAGE_SUFFIX)) $(BUILD_DIST)/libxml2-utils/$(MEMO_PREFIX)$(MEMO_SUB_PREFIX)/share/man/man1

	# libxml2.mk Prep libxml2-dev
	cp -a $(BUILD_STAGE)/libxml2/$(MEMO_PREFIX)$(MEMO_SUB_PREFIX)/include $(BUILD_DIST)/libxml2-dev/$(MEMO_PREFIX)$(MEMO_SUB_PREFIX)
	cp -a $(BUILD_STAGE)/libxml2/$(MEMO_PREFIX)$(MEMO_SUB_PREFIX)$(MEMO_ALT_PREFIX)/lib/!(libxml2.16*.dylib) $(BUILD_DIST)/libxml2-dev/$(MEMO_PREFIX)$(MEMO_SUB_PREFIX)$(MEMO_ALT_PREFIX)/lib
	cp -a $(BUILD_STAGE)/libxml2/$(MEMO_PREFIX)$(MEMO_SUB_PREFIX)/bin/xml2-config $(BUILD_DIST)/libxml2-dev/$(MEMO_PREFIX)$(MEMO_SUB_PREFIX)/bin
	cp -a $(BUILD_STAGE)/libxml2/$(MEMO_PREFIX)$(MEMO_SUB_PREFIX)/share/man/man1/xml2-config.1$(MEMO_MANPAGE_SUFFIX) $(BUILD_DIST)/libxml2-dev/$(MEMO_PREFIX)$(MEMO_SUB_PREFIX)/share/man/man1

	# libxml2.mk Prep python3-libxml2
	cp -a $(BUILD_STAGE)/libxml2/$(MEMO_PREFIX)$(MEMO_SUB_PREFIX)/lib/python3 $(BUILD_DIST)/python3-libxml2/$(MEMO_PREFIX)$(MEMO_SUB_PREFIX)/lib

	# libxml2.mk Sign
	$(call SIGN,libxml2-16,general.xml)
	$(call SIGN,libxml2-utils,general.xml)
	$(call SIGN,python3-libxml2,general.xml)

	# libxml2.mk Make .debs
	$(call PACK,libxml2-16,DEB_LIBXML2_V)
	$(call PACK,libxml2-utils,DEB_LIBXML2_V)
	$(call PACK,libxml2-dev,DEB_LIBXML2_V)
	$(call PACK,python3-libxml2,DEB_LIBXML2_V)

	# libxml2.mk Build cleanup
	rm -rf $(BUILD_DIST)/{python3-,}libxml2{-16,-dev,-utils}

.PHONY: libxml2 libxml2-package
