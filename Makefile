EMACS   ?= emacs
PACKAGE := agnostic-translate.el

.PHONY: all check lint compile clean help

all: lint compile

check: all

help:
	@echo "Targets:"
	@echo "  lint     Run package-lint (auto-installs from MELPA if missing)"
	@echo "  compile  Byte-compile with warnings as errors"
	@echo "  clean    Remove .elc files"
	@echo "  all      lint + compile (mirrors CI; alias: check)"
	@echo "  help     This message"
	@echo ""
	@echo "Override Emacs with EMACS=...; e.g. make compile EMACS=/usr/bin/emacs29"

lint:
	$(EMACS) --batch \
	  --eval "(require 'package)" \
	  --eval "(add-to-list 'package-archives '(\"melpa\" . \"https://melpa.org/packages/\"))" \
	  --eval "(package-initialize)" \
	  --eval "(unless (package-installed-p 'package-lint) (package-refresh-contents) (package-install 'package-lint))" \
	  -l package-lint \
	  -f package-lint-batch-and-exit \
	  $(PACKAGE)

compile: clean
	$(EMACS) --batch \
	  --eval "(setq byte-compile-error-on-warn t)" \
	  -L . \
	  -f batch-byte-compile $(PACKAGE)

clean:
	rm -f *.elc

.PHONY: major minor patch build rev bump-version
major: BUMP := major
minor: BUMP := minor
patch: BUMP := patch
build: BUMP := build
rev:   BUMP := rev
major minor patch build rev: bump-version

bump-version:
	@set -e; \
	cur=`sed -n 's/^;; Package-Version: *\([0-9.]*\)$$/\1/p' "$(PACKAGE)"`; \
	printf '%s\n' "$$cur" | grep -Eq '^[0-9]+(\.[0-9]+){2}(\.[0-9]+\.[0-9]{8}\.[0-9]+)?$$' || { echo "error: could not read version from package header"; exit 1; }; \
	set -- `echo "$$cur" | tr '.' ' '`; \
	maj=$${1:-0}; min=$${2:-0}; pat=$${3:-0}; bld=$${4:-0}; olddate=$${5:-0}; rev=$${6:-0}; \
	today=`date +%Y%m%d`; \
	case "$(BUMP)" in \
	  major) maj=$$((maj+1)); min=0; pat=0; bld=0; rev=0 ;; \
	  minor) min=$$((min+1)); pat=0; bld=0; rev=0 ;; \
	  patch) pat=$$((pat+1)); bld=0; rev=0 ;; \
	  build) bld=$$((bld+1)); rev=0 ;; \
	  rev)   if [ "$$olddate" = "$$today" ]; then rev=$$((rev+1)); else rev=0; fi ;; \
	  *) echo "usage: make major|minor|patch|build|rev"; exit 1 ;; \
	esac; \
	new="$$maj.$$min.$$pat.$$bld.$$today.$$rev"; \
	NEW_VERSION="$$new" perl -pi -e \
	  's/^(;; Package-Version: )[0-9][0-9.]*/$$1.$$ENV{NEW_VERSION}/e' "$(PACKAGE)"; \
	echo "$(PACKAGE): $$cur -> $$new"

ELPA_TOOLS ?= $(abspath ../elpa)
-include $(ELPA_TOOLS)/package.mk
