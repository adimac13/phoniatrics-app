#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BUILD_DIR="${1:-$SCRIPT_DIR/build-ios-arm64}"
OUT_DIR="${2:-}"

if [[ ! -f "$SCRIPT_DIR/third_party/parselmouth/praat/CMakeLists.txt" ]]; then
  echo "Error: Parselmouth submodule missing. Run: git submodule update --init --recursive" >&2
  exit 1
fi

cmake -S "$SCRIPT_DIR" -B "$BUILD_DIR" \
  -DCMAKE_SYSTEM_NAME=iOS \
  -DCMAKE_OSX_SYSROOT=iphoneos \
  -DCMAKE_OSX_ARCHITECTURES=arm64 \
  -DCMAKE_OSX_DEPLOYMENT_TARGET=16.0 \
  -DCMAKE_BUILD_TYPE=Release \
  -DCMAKE_TRY_COMPILE_TARGET_TYPE=STATIC_LIBRARY \
  -DCMAKE_POLICY_VERSION_MINIMUM=3.5 \
  -DEKSTRAKTOR_FFI=ON

JOBS="$(sysctl -n hw.ncpu 2>/dev/null || echo 4)"
cmake --build "$BUILD_DIR" --target glos --parallel "$JOBS"

FRAMEWORK="$BUILD_DIR/glos.framework"
BINARY="$FRAMEWORK/glos"

if [[ ! -f "$BINARY" ]]; then
  echo "Error: Expected framework binary not found at $BINARY" >&2
  exit 1
fi

echo "Install name:"
otool -D "$BINARY"

REQUIRED_SYMBOLS=(
  _glos_sprawdz_nagranie
  _glos_analizuj_plik
  _glos_spektrogram
  _glos_zwolnij
  _glos_zwolnij_bufor
)
EXPORTED="$(nm -gU "$BINARY")"
for sym in "${REQUIRED_SYMBOLS[@]}"; do
  if ! grep -q " $sym\$" <<< "$EXPORTED"; then
    echo "Error: Missing exported FFI symbol $sym in $BINARY" >&2
    exit 1
  fi
done
echo "Verified all required FFI symbols in $FRAMEWORK"

if [[ -n "$OUT_DIR" ]]; then
  mkdir -p "$OUT_DIR"
  rm -rf "$OUT_DIR/glos.framework"
  cp -R "$FRAMEWORK" "$OUT_DIR/glos.framework"
  echo "Copied glos.framework to $OUT_DIR/glos.framework"
fi
