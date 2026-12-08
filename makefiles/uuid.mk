ifneq ($(PROCURSUS),1)
$(error Use the main Makefile)
endif


ifeq ($(shell [ "$(CFVER_WHOLE)" -ge 1600 ] && echo 1),1)
UUID_VERSION := $(UUID_CF1600_VERSION)
uuid-setup: uuid_CF1600-setup
uuid: uuid_CF1600
uuid-package: uuid_CF1600-package

else
UUID_VERSION := $(UUID_CFbase_VERSION)
uuid-setup: uuid_CFbase-setup
uuid: uuid_CFbase
uuid-package: uuid_CFbase-package

endif

STRAPPROJECTS += uuid
