#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
if [ ! -d "$ROOT/Sources" ]; then
  echo "check-forbidden-apis: missing $ROOT/Sources directory" >&2
  exit 2
fi
if [ ! -d "$ROOT/Sources/SIWCLI" ]; then
  echo "check-forbidden-apis: missing $ROOT/Sources/SIWCLI directory" >&2
  exit 2
fi

cd "$ROOT"

symlinks="$(find Sources -type l 2>&1)" || {
  echo "check-forbidden-apis: find error scanning Sources: $symlinks" >&2
  exit 2
}
if [ -n "$symlinks" ]; then
  echo "check-forbidden-apis: symlinks are forbidden under Sources/:" >&2
  echo "$symlinks" >&2
  exit 2
fi

found=0

join_ere() {
  local IFS='|'
  printf '%s' "$*"
}

fast_check_dir() {
  local dir="$1"
  local ere="$2"
  local out rc=0
  out="$(grep -RnE -- "$ere" "$dir" 2>&1)" || rc=$?
  if [ "$rc" -ge 2 ]; then
    echo "check-forbidden-apis: grep error scanning $dir: $out" >&2
    exit 2
  fi
  return "$rc"
}

scan_grep() {
  local dir="$1" sym="$2" flag="$3" pat="$4"
  local out rc=0
  out="$(grep -Rn"$flag" -- "$pat" "$dir" 2>&1)" || rc=$?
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

sources_lit_ere="$(join_ere "${FORBIDDEN_SOURCES_LITERAL[@]}")"
sources_word_ere="(^|[^[:alnum:]_])($(join_ere "${FORBIDDEN_SOURCES_WORD[@]}"))([^[:alnum:]_]|$)"
sources_ere="${sources_lit_ere}|${sources_word_ere}"
if fast_check_dir "Sources" "$sources_ere"; then
  for sym in "${FORBIDDEN_SOURCES_LITERAL[@]}"; do
    scan_grep "Sources" "$sym" F "$sym"
  done

  for sym in "${FORBIDDEN_SOURCES_WORD[@]}"; do
    scan_grep "Sources" "$sym" E "(^|[^[:alnum:]_])${sym}([^[:alnum:]_]|$)"
  done
fi

cli_ere="$(join_ere "${FORBIDDEN_CLI_LITERAL[@]}")"
if fast_check_dir "Sources/SIWCLI" "$cli_ere"; then
  for sym in "${FORBIDDEN_CLI_LITERAL[@]}"; do
    scan_grep "Sources/SIWCLI" "$sym" F "$sym"
  done
fi

exit "$found"
