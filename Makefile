INSTALLED_RUBY_VERSION := $(shell rbenv version 2>/dev/null | awk '{print $$1}')
REQUIRED_RUBY_VERSION := $(shell cat .ruby-version)
BOOTSTRAP_PATH := $(shell bundle info bootstrap | grep "Path:" | awk '{print $$2}')
POPPER_PATH := $(shell bundle info popper | grep "Path:" | awk '{print $$2}')

.PHONY: set-local-path
set-local-path:
	bundle config set --local path 'vendor/bundle'
.PHONY: setup-env
setup-env:
	@command -v rbenv >/dev/null 2>&1 || (brew install rbenv --quiet && brew link rbenv --quiet)
	@command -v ruby-build >/dev/null 2>&1 || (brew install ruby-build --quiet && brew link ruby-build --quiet)
	@command -v git-lfs >/dev/null 2>&1 || (brew install git-lfs --quiet && brew link git-lfs --quiet)

	@if [ "$(INSTALLED_RUBY_VERSION)" != "$(REQUIRED_RUBY_VERSION)" ]; then \
		echo "Updating ruby and cleaning vendor/bundle to ensure compatibility"; \
		brew upgrade ruby-build && \
		rbenv install -s && \
		rm -rf vendor/bundle; \
	fi

	gem install bundler --quiet
	bundle config set --local path 'vendor/bundle'
	bundle install --quiet
	git lfs install

.PHONY: clean-vendor
clean-vendor:
	rm -rf vendor/bundle
	rm -rf .bundle/config

.PHONY: install
install: set-local-path
	bundle install

.PHONY: setup-bootstrap
setup-bootstrap:
	mkdir -p _sass/bootstrap
	cp -r ${BOOTSTRAP_PATH}/assets/stylesheets/* _sass/bootstrap/

	mkdir -p assets/js/bootstrap
	cp -r ${BOOTSTRAP_PATH}/assets/javascripts/* assets/js/bootstrap/

	mkdir -p assets/js/popper
	cp -r ${POPPER_PATH}/assets/javascripts/* assets/js/popper/

.PHONY: update
update:
	bundle update

.PHONY: clean
clean: set-local-path
	bundle exec jekyll clean

.PHONY: serve
serve: clean
	bundle exec jekyll serve

.PHONY: build
build: clean
	bundle exec jekyll build

.PHONY: doctor
doctor: set-local-path
	bundle exec jekyll doctor

.PHONY: check
check: install
	bundle exec htmlproofer --enforce_https --ignore-status-codes "301,403,405,429" ./_site
