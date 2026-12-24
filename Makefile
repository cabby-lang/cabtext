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

install: cabtext
	install -Dm755 cabtext $(DESTDIR)$(PREFIX)/bin/cabtext
	install -Dm644 cabtext.desktop $(DESTDIR)$(PREFIX)/share/applications/cabtext.desktop
	install -Dm644 data/cabtext.settings $(DESTDIR)$(PREFIX)/share/cabby/settings/cabtext.settings

uninstall:
	rm -f $(DESTDIR)$(PREFIX)/bin/cabtext $(DESTDIR)$(PREFIX)/share/applications/cabtext.desktop $(DESTDIR)$(PREFIX)/share/cabby/settings/cabtext.settings

clean:
	rm -f cabtext

.PHONY: all check test install uninstall clean
