# Managed by copier — baseline imported from lib/just/base.just
set allow-duplicate-recipes

import 'lib/just/base.just'

# ~~~ Add project-specific recipes below this line ~~~

# Build release binary
build:
	#!/usr/bin/env bash
	set -euo pipefail
	if [ "$(uname -s)" != Darwin ]; then
		echo "Swift recipes run on macOS only; skipping"
		exit 0
	fi
	source scripts/swift-env.sh
	swift build -c release --explicit-target-dependency-import-check error --product secure-input-watch

# Run unit tests
test:
	#!/usr/bin/env bash
	set -euo pipefail
	scripts/test-check-forbidden-apis.sh
	if [ "$(uname -s)" != Darwin ]; then
		echo "Swift recipes run on macOS only; skipping"
		exit 0
	fi
	source scripts/swift-env.sh
	swift test --explicit-target-dependency-import-check error --skip IntegrationTests

# Run integration tests
test-integration:
	#!/usr/bin/env bash
	set -euo pipefail
	echo "No integration tests yet"

# Remove build artifacts
clean:
	rm -rf .build build

# Format code
fmt:
	#!/usr/bin/env bash
	set -euo pipefail
	nix fmt -- .
	if [ "$(uname -s)" != Darwin ]; then
		echo "Swift recipes run on macOS only; skipping"
		exit 0
	fi
	source scripts/swift-env.sh
	xcrun swift-format format --in-place --recursive Sources Tests Package.swift
