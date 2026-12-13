HERE     := $(ENV_PATH)/conf/tools/opencode
CONF     := $(HERE)/conf
OPENCODE := $(HOME)/.config/opencode

__CLI   := $(CONF)/cli.json
__CLI__ := $(OPENCODE)/cli.json

__CONF   := $(CONF)/opencode.json
__CONF__ := $(OPENCODE)/opencode.json

__RETRY   := $(CONF)/plugins/deploy-ai-retry.ts
__RETRY__ := $(OPENCODE)/plugins/deploy-ai-retry.ts

include $(ENV_PATH)/helper/helper.mk

configure:
	$(call __link,file,$(__CLI),$(__CLI__))
	$(call __link,file,$(__CONF),$(__CONF__))
	$(call __link,file,$(__RETRY),$(__RETRY__))
