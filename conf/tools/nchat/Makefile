HERE  := $(ENV_PATH)/conf/tools/nchat
CONF  := $(HERE)/conf
NCHAT := $(HOME)/.config/nchat

__APP   := $(CONF)/app.conf
__COLOR := $(CONF)/color.conf
__KEY   := $(CONF)/key.conf
__UI    := $(CONF)/ui.conf
__APP__   := $(NCHAT)/app.conf
__COLOR__ := $(NCHAT)/color.conf
__KEY__   := $(NCHAT)/key.conf
__UI__    := $(NCHAT)/ui.conf

include $(ENV_PATH)/helper/helper.mk

configure:
	$(call __link,file,$(__APP),$(__APP__))
	$(call __link,file,$(__COLOR),$(__COLOR__))
	$(call __link,file,$(__KEY),$(__KEY__))
	$(call __link,file,$(__UI),$(__UI__))
