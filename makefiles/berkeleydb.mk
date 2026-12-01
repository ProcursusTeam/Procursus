ifneq ($(PROCURSUS),1)
$(error Use the main Makefile)
endif


ifeq ($(shell [ "$(CFVER_WHOLE)" -ge 600 ] && echo 1),1)
BDB_VERSION := $(BDB_CF600_VERSION)
berkeleydb-setup: berkeleydb_CF600-setup
berkeleydb: berkeleydb_CF600
berkeleydb-package: berkeleydb_CF600-package

else
BDB_VERSION := $(BDB_CFBASE_VERSION)
berkeleydb-setup: berkeleydb_CFbase-setup
berkeleydb: berkeleydb_CFbase
berkeleydb-package: berkeleydb_CFbase-package

endif

SUBPROJECTS += berkeleydb