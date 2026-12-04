#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
if [ ! -d "$ROOT/Sources" ]; then
  echo "check-forbidden-apis: missing $ROOT/Sources directory" >&2
  exit 2
fi

cd "$ROOT"

found=0

scan_literal() {
  local dir="$1"
  local sym="$2"
  local out rc=0
  out="$(grep -rnF -- "$sym" "$dir" 2>&1)" || rc=$?
  if [ "$rc" -ge 2 ]; then
    echo "check-forbidden-apis: grep error scanning $dir for $sym: $out" >&2
    exit 2
  fi
  if [ "$rc" -eq 0 ]; then
    found=1
    while IFS= read -r line; do
      [ -n "$line" ] || continue
      local file_part="${line%%:*}"
      local rest="${line#*:}"
      local line_part="${rest%%:*}"
      echo "${file_part}:${line_part}: forbidden API ${sym}"
    done <<< "$out"
  fi
}

scan_word() {
  local dir="$1"
  local sym="$2"
  local pat="(^|[^[:alnum:]_])${sym}([^[:alnum:]_]|$)"
  local out rc=0
  out="$(grep -rnE -- "$pat" "$dir" 2>&1)" || rc=$?
  if [ "$rc" -ge 2 ]; then
    echo "check-forbidden-apis: grep error scanning $dir for $sym: $out" >&2
    exit 2
  fi
  if [ "$rc" -eq 0 ]; then
    found=1
    while IFS= read -r line; do
      [ -n "$line" ] || continue
      local file_part="${line%%:*}"
      local rest="${line#*:}"
      local line_part="${rest%%:*}"
      echo "${file_part}:${line_part}: forbidden API ${sym}"
    done <<< "$out"
  fi
}

FORBIDDEN_SOURCES_LITERAL=(
  EnableSecureEventInput
  DisableSecureEventInput
  CGEventTap
  CGEventTapCreate
  CGEventPost
  postToPid
  postToPSN
  CGPreflightListenEventAccess
  CGRequestListenEventAccess
  CGPreflightPostEventAccess
  CGRequestPostEventAccess
  addGlobalMonitorForEvents
  addLocalMonitorForEvents
  IOHID
  kAXValueAttribute
  kAXFocusedUIElementAttribute
  AXFocusedUIElement
  AXEnhancedUserInterface
  AXManualAccessibility
  _AXUIElementGetWindow
)

FORBIDDEN_SOURCES_WORD=(
  CGEvent
  AXValue
  dlopen
  dlsym
)

FORBIDDEN_CLI_LITERAL=(
  ApplicationServices
  AXUIElement
  AXIsProcessTrusted
  AXObserver
  HIServices
  NSAppleScript
  NSAppleEventDescriptor
  AEDeterminePermission
  OSAScript
  osascript
  AECreateAppleEvent
  AESendMessage
  UNUserNotificationCenter
  AccessibilityTrust
  FocusSource
  AXClient
  LiveAXClient
  WindowRefStore
  ChromiumTabs
  ChromiumScripts
  AppleEventParams
  Notifier
  Activation
  SessionSignals
)

for sym in "${FORBIDDEN_SOURCES_LITERAL[@]}"; do
  scan_literal "Sources" "$sym"
done

for sym in "${FORBIDDEN_SOURCES_WORD[@]}"; do
  scan_word "Sources" "$sym"
done

if [ -d "$ROOT/Sources/SIWCLI" ]; then
  for sym in "${FORBIDDEN_CLI_LITERAL[@]}"; do
    scan_literal "Sources/SIWCLI" "$sym"
  done
fi

if [ "$found" -ne 0 ]; then
  exit 1
fi

exit 0
