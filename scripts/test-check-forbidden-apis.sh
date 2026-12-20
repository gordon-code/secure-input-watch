#!/usr/bin/env bash
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TARGET_SCRIPT="$REPO_ROOT/scripts/check-forbidden-apis.sh"

TMP_ROOT="$(mktemp -d)"
trap 'rm -rf "$TMP_ROOT"' EXIT

failures=0

run_case() {
  local name="$1"
  local expected_rc="$2"
  shift 2
  local case_dir="$TMP_ROOT/$name"
  local out_file="$TMP_ROOT/$name.out"
  local rc=0

  mkdir -p "$case_dir/scripts"
  cp "$TARGET_SCRIPT" "$case_dir/scripts/check-forbidden-apis.sh"
  chmod +x "$case_dir/scripts/check-forbidden-apis.sh"

  "$case_dir/scripts/check-forbidden-apis.sh" >"$out_file" 2>&1 || rc=$?

  if [ "$rc" -ne "$expected_rc" ]; then
    echo "FAIL [$name]: expected exit $expected_rc, got $rc" >&2
    cat "$out_file" >&2
    failures=$((failures + 1))
    return
  fi

  local pat
  for pat in "$@"; do
    if [ -n "$pat" ] && ! grep -Fq -- "$pat" "$out_file"; then
      echo "FAIL [$name]: expected output containing '$pat'" >&2
      cat "$out_file" >&2
      failures=$((failures + 1))
      return
    fi
  done

  echo "PASS [$name]"
}

make_clean_tree() {
  local dir="$1"
  mkdir -p "$dir/Sources/SIWCore" "$dir/Sources/SIWPlatform" "$dir/Sources/SIWCLI"
  printf 'public struct CleanCore {}\n' >"$dir/Sources/SIWCore/Clean.swift"
  printf 'public struct CleanPlatform {}\n' >"$dir/Sources/SIWPlatform/Clean.swift"
  printf 'struct CleanCLI {}\n' >"$dir/Sources/SIWCLI/Main.swift"
}

# 1. Clean tree exits 0
make_clean_tree "$TMP_ROOT/clean"
run_case "clean" 0

# 2. Missing Sources exits 2
mkdir -p "$TMP_ROOT/missing-sources"
run_case "missing-sources" 2 "missing"

# 3. Missing Sources/SIWCLI exits 2
mkdir -p "$TMP_ROOT/missing-cli/Sources/SIWCore"
run_case "missing-cli" 2 "SIWCLI"

# 4. File symlink under Sources/ exits 2
make_clean_tree "$TMP_ROOT/file-symlink"
ln -s "Clean.swift" "$TMP_ROOT/file-symlink/Sources/SIWCore/Link.swift"
run_case "file-symlink" 2 "symlinks are forbidden"

# 5. Directory symlink under Sources/ exits 2
make_clean_tree "$TMP_ROOT/dir-symlink"
ln -s "../SIWCLI" "$TMP_ROOT/dir-symlink/Sources/SIWCore/LinkDir"
run_case "dir-symlink" 2 "symlinks are forbidden"

# 6. FORBIDDEN_SOURCES_LITERAL match exits 1 with file:line diagnostic
make_clean_tree "$TMP_ROOT/sources-literal"
printf 'let _ = EnableSecureEventInput\n' >"$TMP_ROOT/sources-literal/Sources/SIWCore/Bad.swift"
run_case "sources-literal" 1 "Sources/SIWCore/Bad.swift:1: forbidden API EnableSecureEventInput"

# 7. FORBIDDEN_SOURCES_WORD whole-word match exits 1
make_clean_tree "$TMP_ROOT/sources-word-match"
printf 'let _ = CGEvent.tapCreate\n' >"$TMP_ROOT/sources-word-match/Sources/SIWCore/BadWord.swift"
printf 'let _ = dlopen("x", 0)\n' >"$TMP_ROOT/sources-word-match/Sources/SIWCore/BadDlopen.swift"
run_case "sources-word-match" 1 \
  "Sources/SIWCore/BadWord.swift:1: forbidden API CGEvent" \
  "Sources/SIWCore/BadDlopen.swift:1: forbidden API dlopen"

# 8. FORBIDDEN_SOURCES_WORD substring non-match exits 0
make_clean_tree "$TMP_ROOT/sources-word-nonmatch"
cat <<'EOF' >"$TMP_ROOT/sources-word-nonmatch/Sources/SIWCore/AllowedWords.swift"
struct MyCGEventWrapper {}
struct AXValueHelper {}
func my_dlopen_shim() {}
let dlsym_ptr = 0
EOF
run_case "sources-word-nonmatch" 0

# 9. FORBIDDEN_CLI_LITERAL match in Sources/SIWCLI exits 1
make_clean_tree "$TMP_ROOT/cli-literal-match"
printf 'import ApplicationServices\n' >"$TMP_ROOT/cli-literal-match/Sources/SIWCLI/BadCLI.swift"
run_case "cli-literal-match" 1 "Sources/SIWCLI/BadCLI.swift:1: forbidden API ApplicationServices"

# 10. FORBIDDEN_CLI_LITERAL in Sources/SIWPlatform (outside SIWCLI) exits 0
make_clean_tree "$TMP_ROOT/cli-literal-scoped"
printf 'import ApplicationServices\nlet _ = AXUIElementCreateSystemWide()\n' \
  >"$TMP_ROOT/cli-literal-scoped/Sources/SIWPlatform/Allowed.swift"
run_case "cli-literal-scoped" 0

if [ "$failures" -ne 0 ]; then
  echo "$failures test(s) failed" >&2
  exit 1
fi
