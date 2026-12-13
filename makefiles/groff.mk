ifneq ($(PROCURSUS),1)
$(error Use the main Makefile)
endif

SUBPROJECTS    += groff
GROFF_VERSION  := 1.25.0
DEB_GROFF_V    ?= $(GROFF_VERSION)

###
#
# TODO: Revisit this and its dependencies at a later date.
#
###

groff-setup: setup
	$(call DOWNLOAD_FILES,$(BUILD_SOURCE),https://ftpmirror.gnu.org/groff/groff-$(GROFF_VERSION).tar.gz{$(comma).sig})
	$(call PGP_VERIFY,groff-$(GROFF_VERSION).tar.gz)
	$(call EXTRACT_TAR,groff-$(GROFF_VERSION).tar.gz,groff-$(GROFF_VERSION),groff)
	$(call EXTRACT_TAR,groff-$(GROFF_VERSION).tar.gz,groff-$(GROFF_VERSION),groff/native)
	$(call DO_PATCH,groff,groff,-p1)

ifneq ($(wildcard $(BUILD_WORK)/groff/.build_complete),)
groff:
	@echo "Using previously built groff."
else
groff: groff-setup
	cd $(BUILD_WORK)/groff/native && autoreconf -fi && unset CC CXX LD CFLAGS CPPFLAGS CXXFLAGS LDFLAGS && \
	./configure --with-x=no --without-uchardet && \
	$(MAKE) -C $(BUILD_WORK)/groff/native
	cd $(BUILD_WORK)/groff && autoreconf -fi && ./configure -C \
		$(DEFAULT_CONFIGURE_FLAGS) \
		--with-x=no \
		--without-uchardet
	+$(MAKE) -C $(BUILD_WORK)/groff \
		AR="$(AR)" \
		GROFFBIN="$(BUILD_WORK)/groff/native/groff" \
		GROFF_BIN_PATH="$(BUILD_WORK)/groff/native"
	+$(MAKE) -C $(BUILD_WORK)/groff install \
		DESTDIR=$(BUILD_STAGE)/groff
	$(call AFTER_BUILD)
endif

groff-package: groff-stage
	# groff.mk Package Structure
	rm -rf $(BUILD_DIST)/groff

	# groff.mk Prep groff
	cp -a $(BUILD_STAGE)/groff $(BUILD_DIST)

	# groff.mk Sign
	$(call SIGN,groff,general.xml)

	# groff.mk Make .debs
	$(call PACK,groff,DEB_GROFF_V)

	# groff.mk Build cleanup
	rm -rf $(BUILD_DIST)/groff

.PHONY: groff groff-package
