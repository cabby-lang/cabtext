# CabText: a plain text editor for Cabpatch, in Cabby.
#
#   make            cabtext, compiled
#   make check      type- and ownership-check it, and its style
#   make test       its tests (tests/run.sh): the colours on their own, and
#                   its window run by a script with no screen
#   make install    into $(PREFIX)/bin, with a .desktop file and its settings
#   make uninstall  takes them out again
#
# Needs Cabby 1.99.0 or newer (the look, settings, text typed as text, the
# clipboard, the open, save and print dialogs).

CABBY   ?= cabby
PREFIX  ?= /usr/local
SOURCES := $(wildcard src/*.cby)

all: cabtext

cabtext: $(SOURCES)
	$(CABBY) -c src/cabtext.cby -o $@

check:
	$(CABBY) --check src/cabtext.cby
	$(CABBY) --style src/cabtext.cby src/syntax.cby
	$(CABBY) --check tests/syntax.cby

test: cabtext
	tests/run.sh ./cabtext

# CabText as a Mac app (CabText.app: its icon in Launchpad, the Dock and
# Spotlight), made by Cabby's cabby-mac-app; make install on a Mac puts it
# in /Applications (APPLICATIONS=~/Applications: your own alone)
APPLICATIONS ?= /Applications
# (beside the cabby it's built with, if that's Cabby's own folder; else installed)
CABBY_MAC_APP ?= $(if $(wildcard $(dir $(CABBY))tools/cabby-mac-app),$(dir $(CABBY))tools/cabby-mac-app,cabby-mac-app)
CabText.app: cabtext data/cabtext.svg
	$(CABBY_MAC_APP) CabText ./cabtext data/cabtext.svg --files "To open and save your files there."

install: cabtext
	mkdir -p $(dir $(DESTDIR)$(PREFIX)/bin/cabtext)
	install -m755 cabtext $(DESTDIR)$(PREFIX)/bin/cabtext
	mkdir -p $(dir $(DESTDIR)$(PREFIX)/share/applications/cabtext.desktop)
	install -m644 cabtext.desktop $(DESTDIR)$(PREFIX)/share/applications/cabtext.desktop
	mkdir -p $(dir $(DESTDIR)$(PREFIX)/share/cabby/settings/cabtext.settings)
	install -m644 data/cabtext.settings $(DESTDIR)$(PREFIX)/share/cabby/settings/cabtext.settings
ifeq ($(shell uname -s),Darwin)
	@# (on a Mac: CabText.app in Applications, opened from Launchpad and the Dock)
	@# (with a Cabby that has cabby-mac-app, 1.114 or newer: else said, and left)
	@if command -v $(CABBY_MAC_APP) > /dev/null 2>&1; then \
		$(MAKE) CabText.app && mkdir -p $(DESTDIR)$(APPLICATIONS) && rm -rf $(DESTDIR)$(APPLICATIONS)/CabText.app && \
		cp -R CabText.app $(DESTDIR)$(APPLICATIONS)/CabText.app && \
		echo "CabText is in $(APPLICATIONS): open it from Launchpad or Spotlight (and keep it in the Dock)"; \
	else echo "No CabText.app: this Cabby hasn't cabby-mac-app (it's in 1.114 and newer)"; fi
endif

uninstall:
	rm -rf $(DESTDIR)$(APPLICATIONS)/CabText.app
	rm -f $(DESTDIR)$(PREFIX)/bin/cabtext $(DESTDIR)$(PREFIX)/share/applications/cabtext.desktop $(DESTDIR)$(PREFIX)/share/cabby/settings/cabtext.settings

clean:
	rm -f cabtext
	rm -rf CabText.app

.PHONY: all check test install uninstall clean

# A newer Cabby: the programs built again with it. Each carries Cabby's
# runtime inside it, so a fix in Cabby (a library's, the gui's) reaches a
# program only when it's built again, not when only Cabby is.
CABBY_BUILT := $(firstword $(shell command -v $(CABBY) 2>/dev/null))
cabtext: $(CABBY_BUILT)
