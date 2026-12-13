# Allow `make install` directly from this directory on a fresh machine.
# Find the repo root by walking up to helper/helper.mk.
ENV_PATH ?= $(shell d="$(CURDIR)"; while [ ! -f "$$d/helper/helper.mk" ] && [ "$$d" != "/" ]; do d="$$(dirname "$$d")"; done; printf '%s\n' "$$d")

HERE     := $(CURDIR)
W3M      := $(HOME)/.w3m
PREFIX   ?= $(HOME)/.local
BINDIR   ?= $(HOME)/bin
PREBUILT := $(HERE)/prebuilt

__CONF   := $(HERE)/config
__KEYMAP := $(HERE)/keymap
__CONF__   := $(W3M)/config
__KEYMAP__ := $(W3M)/keymap

include $(ENV_PATH)/helper/helper.mk

.PHONY: all install configure build prebuilt

all: install

configure:
	$(call __link,file,$(__CONF),$(__CONF__))
	$(call __link,file,$(__KEYMAP),$(__KEYMAP__))

# Build from source and install it.
build:
	PREFIX="$(PREFIX)" BINDIR="$(BINDIR)" $(HERE)/build-patched-w3m.sh

# Refresh the committed binaries from an installed build.
prebuilt: build
	@set -e; \
	install -Dm755 "$(BINDIR)/w3m" "$(PREBUILT)/w3m"; \
	install -Dm755 "$(PREFIX)/libexec/w3m/w3mimgdisplay" "$(PREBUILT)/w3mimgdisplay"; \
	install -Dm755 "$(PREFIX)/libexec/w3m/inflate" "$(PREBUILT)/inflate"; \
	$(STRIP) "$(PREBUILT)/w3m" "$(PREBUILT)/w3mimgdisplay" 2>/dev/null || true

STRIP ?= strip

# Install the prebuilt binary: no compiler, source checkout or network needed.
install: configure
	@set -e; \
	install -Dm755 "$(PREBUILT)/w3m" "$(BINDIR)/w3m"; \
	install -Dm755 "$(PREBUILT)/w3mimgdisplay" "$(PREFIX)/libexec/w3m/w3mimgdisplay"; \
	install -Dm755 "$(PREBUILT)/inflate" "$(PREFIX)/libexec/w3m/inflate"; \
	if [ "$(BINDIR)" != "$(PREFIX)/bin" ]; then \
	    mkdir -p "$(PREFIX)/bin"; \
	    ln -sfn "$(BINDIR)/w3m" "$(PREFIX)/bin/w3m"; \
	fi; \
	"$(BINDIR)/w3m" -version
