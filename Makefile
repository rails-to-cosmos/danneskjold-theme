PACKAGE := danneskjold-theme.el
PKG_FILE := danneskjold-theme-pkg.el

.PHONY: version
version:
	@sed -n 's/^;; Package-Version: //p' $(PACKAGE)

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
	NEW_VERSION="$$new" perl -pi -e \
	  's/^(\(define-package "danneskjold-theme" ")[0-9.]+/$$1.$$ENV{NEW_VERSION}/e' "$(PKG_FILE)"; \
	echo "$(PACKAGE): $$cur -> $$new"

ELPA_TOOLS ?= $(abspath ../elpa)
-include $(ELPA_TOOLS)/package.mk
