
SHELL := /bin/bash

VERSION := $(shell jq -r '.version' metadata.json)

.PHONY: check pack pack-zip production install

# Run all project checks
check:
	./scripts/check-all.sh

# Build the extension and install it
pack:
	./scripts/pack-install.sh

# Build the extension ZIP
pack-zip:
	./scripts/pack.sh
	@echo "Artifacts in dist/"

# Complete production validation and build
production: check pack-zip
	@echo "Production build successful"
	@echo "Version: $(VERSION)"
	@echo "Artifacts:"
	@ls -lh dist/*.zip

# Install the extension
install:
	./scripts/install-extension.sh

