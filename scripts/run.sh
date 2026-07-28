#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BUILD_DIR="$ROOT_DIR/build"

CLANG_BIN="${CLANG:-clang}"
OPT_BIN="${OPT:-opt}"
LLVM_CONFIG_BIN="${LLVM_CONFIG:-llvm-config}"

for tool in cmake "$CLANG_BIN" "$OPT_BIN" "$LLVM_CONFIG_BIN"; do
  command -v "$tool" >/dev/null 2>&1 || {
    echo "Required tool not found: $tool" >&2
    exit 1
  }
done

LLVM_MAJOR="$($LLVM_CONFIG_BIN --version | cut -d. -f1)"
CLANG_MAJOR="$($CLANG_BIN --version | sed -n 's/.*version \([0-9][0-9]*\).*/\1/p' | head -n 1)"

if [[ -n "$CLANG_MAJOR" && "$LLVM_MAJOR" != "$CLANG_MAJOR" ]]; then
  echo "LLVM/Clang version mismatch: llvm-config=$LLVM_MAJOR, clang=$CLANG_MAJOR" >&2
  echo "Set CLANG, OPT, and LLVM_CONFIG to matching binaries." >&2
  exit 1
fi

cmake -S "$ROOT_DIR" -B "$BUILD_DIR" \
  -DLLVM_DIR="$($LLVM_CONFIG_BIN --cmakedir)"
cmake --build "$BUILD_DIR"

"$CLANG_BIN" -O0 -Xclang -disable-O0-optnone -emit-llvm -S \
  "$ROOT_DIR/examples/sample.c" -o "$BUILD_DIR/sample.ll"

PLUGIN="$(find "$BUILD_DIR" -type f \
  \( -name '*MemoryAccessCounter.so' \
     -o -name '*MemoryAccessCounter.dylib' \) | head -n 1)"

if [[ -z "$PLUGIN" ]]; then
  echo "MemoryAccessCounter plugin not found under $BUILD_DIR" >&2
  exit 1
fi

"$OPT_BIN" -load-pass-plugin="$PLUGIN" \
  -passes=memory-access-counter \
  -disable-output "$BUILD_DIR/sample.ll" 2>&1 | tee "$BUILD_DIR/output.txt"

echo
echo "Output saved to: $BUILD_DIR/output.txt"

