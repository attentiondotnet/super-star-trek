# Makefile for the SST2K project
#
# SPDX-FileCopyrightText: (C) Eric S. Raymond <esr@thyrsus.com>
# SPDX-License-Identifier: BSD-2-Clause

PREFIX      ?= /usr/local
BINDIR      ?= $(PREFIX)/bin
DATADIR     ?= $(PREFIX)/share
MANDIR      ?= $(DATADIR)/man

VERSION=$(shell sed <sst -n -e '/version[^=]*= \"*\(.*\)\"/s//\1/p')

# Rules

.PHONY: all clean pylint spellcheck reflow fixme
.PHONY: install uninstall version dist release refresh

# Build

all: sst.6

sst.6: doc/sst.xml
	cd doc; xmlto man sst.xml; mv sst.6 ..

sst.html: doc/sst.xml
	cd doc; xmlto html-nochunks sst.xml; mv sst.html ..

sst-doc.html: doc/sst-doc.xml
	xmlto xhtml-nochunks doc/sst-doc.xml

clean:
	rm -f sst.6 sst.html sst-doc.html
	rm -f *.6 index.html

# Reflow

check: pylint
	@cd tests >/dev/null; $(MAKE) --quiet

pylint:
	@pylint --score=n sst

spellcheck:
	@spellcheck doc/local.dic doc/sst.xml doc/sst-doc.xml doc/HACKING

reflow:
	@black sst

fixme:
	@if command -v rg; then \
		rg --no-heading FIX''ME; \
	else \
		find . -type f -exec grep -n FIX''ME {} /dev/null \; | grep -v "[.]git"; \
	fi
# Install/uninstall

install:
	install -d $(DESTDIR)$(BINDIR)
	install -m 755 super-star-trek $(DESTDIR)$(BINDIR)/super-star-trek
	install -d $(DESTDIR)$(NANDIR)
	install -d $(DESTDIR)$(NANDIR)/man6
	install super-star-trek.1 $(DESTDIR)$(MANDIR)/man1/super-star-trek.6

uninstall:
	rm -f $(DESTDIR)$(BINDIR)/super-star-trek
	rm -f $(DESTDIR)$(MANDIR)/man1/super-star-trek.6

# Export

version:
	@echo $(VERSION)

dist: sst-$(VERSION).tar.gz

SOURCES = sst Makefile control README COPYING NEWS.adoc doc tests

super-star-trek-$(VERSION).tar.gz: $(SOURCES)
	mkdir super-star-trek-$(VERSION)
	cp -r $(SOURCES) super-star-trek-$(VERSION)
	tar -czf super-star-trek-$(VERSION).tar.gz super-star-trek-$(VERSION)
	rm -fr super-star-trek-$(VERSION)
	ls -l super-star-trek-$(VERSION).tar.gz

NEWSVERSION=$(shell sed -n <NEWS.adoc '/^[0-9]/s/:.*//p' | head -1)

SHIPPER = version=$(VERSION) bkgimage=lpt.jpg

release: super-star-trek-$(VERSION).tar.gz sst.html sst-doc.html
	@[ $(VERSION) = $(NEWSVERSION) ] || { echo "Version mismatch!"; exit 1; }
	shipper $(SHIPPER) | sh -e -x

refresh: sst.html
	@[ $(VERSION) = $(NEWSVERSION) ] || { echo "Version mismatch!"; exit 1; }
	shipper -N -w $(SHIPPER)  | sh -e -x

# end
