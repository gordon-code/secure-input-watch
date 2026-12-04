# Sourced bash helper to isolate Apple Xcode toolchain from Nix darwin stdenv.
[ "$(uname -s)" = Darwin ] || { echo "swift-env: not macOS, skipping" >&2; return 1; }

_siw_incoming_dev_dir="${DEVELOPER_DIR:-}"

unset SDKROOT DEVELOPER_DIR CC CXX LD NIX_CFLAGS_COMPILE NIX_LDFLAGS MACOSX_DEPLOYMENT_TARGET LIBRARY_PATH CPATH

if [ -n "${SIW_DEVELOPER_DIR:-}" ]; then
  _siw_dev_dir="$SIW_DEVELOPER_DIR"
elif [ -n "$_siw_incoming_dev_dir" ] && [[ "$_siw_incoming_dev_dir" != /nix/store/* ]]; then
  _siw_dev_dir="$_siw_incoming_dev_dir"
else
  _siw_dev_dir="$(/usr/bin/xcode-select -p 2>/dev/null || true)"
fi
unset _siw_incoming_dev_dir

if [ -z "$_siw_dev_dir" ] || [ ! -d "$_siw_dev_dir" ]; then
  echo "swift-env: invalid DEVELOPER_DIR: ${_siw_dev_dir:-<empty>}" >&2
  unset _siw_dev_dir
  return 1
fi

export DEVELOPER_DIR="$_siw_dev_dir"
unset _siw_dev_dir

export PATH="/usr/bin:${PATH:-}"
