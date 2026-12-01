ifneq ($(PROCURSUS),1)
$(error Use the main Makefile)
endif


ifeq ($(shell [ "$(CFVER_WHOLE)" -ge 1500 ] && echo 1),1)
P11_VERSION := $(P11_CF1500_VERSION)
p11-kit-setup: p11-kit_CF1500-setup
p11-kit: p11-kit_CF1500
p11-kit-package: p11-kit_CF1500-package

else
P11_VERSION := $(P11_CFBASE_VERSION)
p11-kit-setup: p11-kit_CFbase-setup
p11-kit: p11-kit_CFbase
p11-kit-package: p11-kit_CFbase-package

endif

ifneq ($(MINIMAL_STRAP),1)
STRAPPROJECTS += p11-kit
endif