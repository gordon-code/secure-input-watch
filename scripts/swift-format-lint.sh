#!/usr/bin/env bash
set -euo pipefail

if [ "$(uname -s)" != Darwin ]; then
  echo "swift-format: skipped (not macOS)"
  exit 0
fi

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

# shellcheck source=scripts/swift-env.sh
source "$ROOT/scripts/swift-env.sh"

xcrun swift-format lint --strict --recursive Sources Tests Package.swift
