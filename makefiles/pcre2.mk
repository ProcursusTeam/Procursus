ifneq ($(PROCURSUS),1)
$(error Use the main Makefile)
endif


ifeq ($(shell [ "$(CFVER_WHOLE)" -ge 1700 ] && echo 1),1)
PCRE2_VERSION := $(PCRE2_CF1700_VERSION)
pcre2-setup: pcre2_CF1700-setup
pcre2: pcre2_CF1700
pcre2-package: pcre2_CF1700-package

else
PCRE2_VERSION := $(PCRE2_CFbase_VERSION)
pcre2-setup: pcre2_CFbase-setup
pcre2: pcre2_CFbase
pcre2-package: pcre2_CFbase-package

endif

STRAPPROJECTS += pcre2
