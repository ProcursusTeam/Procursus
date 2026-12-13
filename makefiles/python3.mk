ifneq ($(PROCURSUS),1)
$(error Use the main Makefile)
endif

# Temporary package layout to ensure installability on existing big_sur bootstrap
# while bootstrapping macOS 27 bootstrap
# TODO: package the python packages subprojects need instead of injecting a
# virtual environment into the makefile

SUBPROJECTS      += python3
PYTHON3_MAJOR_V  := 3.15
PYTHON3_VERSION  := $(PYTHON3_MAJOR_V).3
DEB_PYTHON3_V    ?= $(PYTHON3_VERSION)

ifeq ($(shell [ "$(CFVER_WHOLE)" -lt 1900 ] && echo 1),1)
PYTHON3_CONFIGURE_FLAGS = ac_cv_func_mkfifoat=no \
	ac_cv_func_mknodat=no
endif

python3-setup: setup
	$(call DOWNLOAD_FILES,$(BUILD_SOURCE),https://www.python.org/ftp/python/$(PYTHON3_VERSION)/Python-$(PYTHON3_VERSION).tar.xz)
	$(call EXTRACT_TAR,Python-$(PYTHON3_VERSION).tar.xz,Python-$(PYTHON3_VERSION),python3)
	$(call EXTRACT_TAR,Python-$(PYTHON3_VERSION).tar.xz,Python-$(PYTHON3_VERSION),python3/native)
	$(call DO_PATCH,python3,python3,-p1)
	sed -i -e 's/-vxworks/-darwin/g' -e 's/system=VxWorks/system=Darwin/g' -e '/readelf for/d' -e 's|LIBFFI_INCLUDEDIR=.*|LIBFFI_INCLUDEDIR="$(BUILD_BASE)$(MEMO_PREFIX)$(MEMO_SUB_PREFIX)/include"|g' $(BUILD_WORK)/python3/configure.ac
	sed -i 's|macOS from a certain macOS|*/\n#include <util.h>\n/*|g' $(BUILD_WORK)/python3/Modules/posixmodule.c
	mkdir -p $(BUILD_WORK)/python3/native

ifneq ($(wildcard $(BUILD_WORK)/python3/.build_complete),)
python3:
	@echo "Using previously built python3."
else
python3: .SHELLFLAGS=-O extglob -c
ifneq (,$(findstring darwin,$(MEMO_TARGET)))
python3: python3-setup gettext libffi ncurses readline xz openssl libgdbm expat
else
python3: python3-setup gettext libffi ncurses readline xz openssl libgdbm expat libxcrypt
endif
	cd $(BUILD_WORK)/python3/native && unset CC CXX LD CFLAGS CPPFLAGS CXXFLAGS LDFLAGS && \
		./configure \
		--without-readline \
		--disable-ipv6 \
		--disable-shared \
		--enable-experimental-jit=no \
		--disable-loadable-sqlite-extensions \
		--with-pkg-config=no \
		--disable-test-modules \
		--with-ensurepip=no \
		--without-static-libpython && \
	$(MAKE) -C $(BUILD_WORK)/python3/native python.exe
	sed -i 's/as_fn_error $$? "Unexpected output of /# /g' $(BUILD_WORK)/python3/configure
	[ "$(UNAME)" != "Darwin" ] && export MACOSX_DEFAULT_ARCH=$(shell uname -m); \
	cd $(BUILD_WORK)/python3 && ./configure -C \
		$(DEFAULT_CONFIGURE_FLAGS) \
		--enable-ipv6 \
		--without-ensurepip \
		--with-system-ffi \
		--with-system-expat \
		--enable-shared \
		--with-lto \
		ac_cv_file__dev_ptmx=no \
		ac_cv_file__dev_ptc=no \
		ac_cv_func_sendfile=no \
		ax_cv_c_float_words_bigendian=no \
		ac_cv_working_tzset=yes \
		--with-build-python=$(BUILD_WORK)/python3/native/python.exe \
		$(PYTHON3_CONFIGURE_FLAGS)
	+$(MAKE) -C $(BUILD_WORK)/python3
	+$(MAKE) -C $(BUILD_WORK)/python3 install \
		DESTDIR=$(BUILD_STAGE)/python3
	mkdir -p $(BUILD_STAGE)/python3/$(MEMO_PREFIX)$(MEMO_SUB_PREFIX)/lib/python3/dist-packages $(BUILD_STAGE)/python3/$(MEMO_PREFIX)$(MEMO_SUB_PREFIX)$(MEMO_ALT_PREFIX)/lib/python$(PYTHON3_MAJOR_V)/dist-packages
	install -m644 $(BUILD_MISC)/python3/EXTERNALLY-MANAGED $(BUILD_STAGE)/python3/$(MEMO_PREFIX)$(MEMO_SUB_PREFIX)/lib/python$(PYTHON3_MAJOR_V)/EXTERNALLY-MANAGED
	sed -e 's|@MEMO_PREFIX@|$(MEMO_PREFIX)|g' -e 's|@MEMO_SUB_PREFIX@|$(MEMO_SUB_PREFIX)|g' < $(BUILD_MISC)/python3/_sysconfigdata__darwin_darwin.py > $(BUILD_STAGE)/python3/$(MEMO_PREFIX)$(MEMO_SUB_PREFIX)/lib/python$(PYTHON3_MAJOR_V)/_sysconfigdata__darwin_darwin.py
	rm -f $(BUILD_STAGE)/python3/$(MEMO_PREFIX)$(MEMO_SUB_PREFIX)/{bin,share/man/man1}/!(*$(PYTHON3_MAJOR_V)*)
	$(call AFTER_BUILD,copy)
endif

python3-package: python3-stage
	# python3.mk Package Structure
	rm -rf $(BUILD_DIST)/python{$(PYTHON3_MAJOR_V),3} $(BUILD_DIST)/libpython$(PYTHON3_MAJOR_V){,-dev}
	mkdir -p \
		$(BUILD_DIST)/python{$(PYTHON3_MAJOR_V),3}/$(MEMO_PREFIX)$(MEMO_SUB_PREFIX) \
		$(BUILD_DIST)/libpython$(PYTHON3_MAJOR_V){,-dev}/$(MEMO_PREFIX)$(MEMO_SUB_PREFIX){,$(MEMO_ALT_PREFIX)}/lib \
		$(BUILD_DIST)/python3/$(MEMO_PREFIX)$(MEMO_SUB_PREFIX)/{bin,share/man/man1}

	# python3.mk Prep python$(PYTHON3_MAJOR_V)
	cp -a $(BUILD_STAGE)/python3/$(MEMO_PREFIX)$(MEMO_SUB_PREFIX)/{bin,share} $(BUILD_DIST)/python$(PYTHON3_MAJOR_V)/$(MEMO_PREFIX)$(MEMO_SUB_PREFIX)

	# python3.mk Prep libpython$(PYTHON3_MAJOR_V)
	cp -a $(BUILD_STAGE)/python3/$(MEMO_PREFIX)$(MEMO_SUB_PREFIX)$(MEMO_ALT_PREFIX)/lib/python$(PYTHON3_MAJOR_V) $(BUILD_DIST)/libpython$(PYTHON3_MAJOR_V)/$(MEMO_PREFIX)$(MEMO_SUB_PREFIX)$(MEMO_ALT_PREFIX)/lib
	cp -a $(BUILD_STAGE)/python3/$(MEMO_PREFIX)$(MEMO_SUB_PREFIX)/lib/{libpython$(PYTHON3_MAJOR_V).dylib,python3,python$(PYTHON3_MAJOR_V)} $(BUILD_DIST)/libpython$(PYTHON3_MAJOR_V)/$(MEMO_PREFIX)$(MEMO_SUB_PREFIX)/lib

	# python3.mk Prep libpython$(PYTHON3_MAJOR_V)-dev
	cp -a $(BUILD_STAGE)/python3/$(MEMO_PREFIX)$(MEMO_SUB_PREFIX)/include $(BUILD_DIST)/libpython$(PYTHON3_MAJOR_V)-dev/$(MEMO_PREFIX)$(MEMO_SUB_PREFIX)
	cp -a $(BUILD_STAGE)/python3/$(MEMO_PREFIX)$(MEMO_SUB_PREFIX)/lib/pkgconfig $(BUILD_DIST)/libpython$(PYTHON3_MAJOR_V)-dev/$(MEMO_PREFIX)$(MEMO_SUB_PREFIX)/lib
	rm -f $(BUILD_DIST)/libpython$(PYTHON3_MAJOR_V)-dev/$(MEMO_PREFIX)$(MEMO_SUB_PREFIX)/lib/pkgconfig/python3{,-embed}.pc

	# python3.mk Prep python3
	$(LN_S) 2to3-$(PYTHON3_MAJOR_V) $(BUILD_DIST)/python3/$(MEMO_PREFIX)$(MEMO_SUB_PREFIX)/bin/2to3
	$(LN_S) idle$(PYTHON3_MAJOR_V) $(BUILD_DIST)/python3/$(MEMO_PREFIX)$(MEMO_SUB_PREFIX)/bin/idle3
	$(LN_S) pydoc$(PYTHON3_MAJOR_V) $(BUILD_DIST)/python3/$(MEMO_PREFIX)$(MEMO_SUB_PREFIX)/bin/pydoc3
	$(LN_S) python$(PYTHON3_MAJOR_V) $(BUILD_DIST)/python3/$(MEMO_PREFIX)$(MEMO_SUB_PREFIX)/bin/python3
	$(LN_S) python$(PYTHON3_MAJOR_V) $(BUILD_DIST)/python3/$(MEMO_PREFIX)$(MEMO_SUB_PREFIX)/bin/python
	$(LN_S) python$(PYTHON3_MAJOR_V)-config $(BUILD_DIST)/python3/$(MEMO_PREFIX)$(MEMO_SUB_PREFIX)/bin/python3-config

	$(LN_S) python$(PYTHON3_MAJOR_V).1$(MEMO_MANPAGE_SUFFIX) $(BUILD_DIST)/python3/$(MEMO_PREFIX)$(MEMO_SUB_PREFIX)/share/man/man1/python3.1$(MEMO_MANPAGE_SUFFIX)
	$(LN_S) python$(PYTHON3_MAJOR_V).1$(MEMO_MANPAGE_SUFFIX) $(BUILD_DIST)/python3/$(MEMO_PREFIX)$(MEMO_SUB_PREFIX)/share/man/man1/python.1$(MEMO_MANPAGE_SUFFIX)

	# python3.mk Sign
	$(call SIGN,python$(PYTHON3_MAJOR_V),general.xml)
	$(call SIGN,libpython$(PYTHON3_MAJOR_V),general.xml)

	# python3.mk Make .debs
	$(call PACK,python$(PYTHON3_MAJOR_V),DEB_PYTHON3_V)
	$(call PACK,libpython$(PYTHON3_MAJOR_V),DEB_PYTHON3_V)
	$(call PACK,libpython$(PYTHON3_MAJOR_V)-dev,DEB_PYTHON3_V)
	$(call PACK,python3,DEB_PYTHON3_V)

	# python3.mk Build cleanup
	rm -rf $(BUILD_DIST)/python{$(PYTHON3_MAJOR_V),3} $(BUILD_DIST)/libpython$(PYTHON3_MAJOR_V){,-dev}

.PHONY: python3 python3-package
