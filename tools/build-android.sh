#!/usr/bin/env bash
# Build a shared libnode.so for Android and stage it with headers.
# Usage: tools/build-android.sh <node-src-dir> <android-ndk-dir> <arm64|arm>
set -euo pipefail

if [ "$#" -ne 3 ]; then
  echo "Usage: $0 <node-src-dir> <android-ndk-dir> <arm64|arm>" >&2
  exit 2
fi

NODE_DIR="$(cd "$1" && pwd)"
NDK_DIR="$(cd "$2" && pwd)"
ARCH="$3"

case "$ARCH" in
  arm64) ABI="arm64-v8a" ;;
  arm) ABI="armeabi-v7a" ;;
  *) echo "Unsupported arch: $ARCH (expected arm64 or arm)" >&2; exit 2 ;;
esac

export NODE_INTL="${NODE_INTL:-none}"
case "$NODE_INTL" in
  none|small-icu|full-icu) ;;
  *) echo "Unsupported NODE_INTL: $NODE_INTL" >&2; exit 2 ;;
esac

STRIP="$NDK_DIR/toolchains/llvm/prebuilt/linux-x86_64/bin/llvm-strip"
if [ ! -x "$STRIP" ]; then
  echo "llvm-strip not found at $STRIP" >&2
  exit 1
fi

cd "$NODE_DIR"
echo "==> Building Node $(cat src/node_version.h 2>/dev/null | awk '/#define NODE_VERSION_STRING/{print $3}' | tr -d '"') for $ABI (NODE_INTL=$NODE_INTL)"
chmod +x tools/android_build.sh tools/copy_libnode_headers.sh
bash ./tools/android_build.sh "$NDK_DIR" 24 "$ARCH"

SRC="$NODE_DIR/out_android/$ABI/libnode.so"
HEADERS="$NODE_DIR/out_android/libnode/include/node"
if [ ! -f "$SRC" ]; then
  echo "Missing build output: $SRC" >&2
  exit 1
fi
if [ ! -d "$HEADERS" ]; then
  echo "Missing headers: $HEADERS" >&2
  exit 1
fi

OUT="$NODE_DIR/out_android/package"
rm -rf "$OUT"
mkdir -p "$OUT/include"
cp "$SRC" "$OUT/libnode.so"
cp -R "$HEADERS" "$OUT/include/node"

BEFORE="$(stat -c%s "$OUT/libnode.so")"
"$STRIP" --strip-unneeded "$OUT/libnode.so"
AFTER="$(stat -c%s "$OUT/libnode.so")"
echo "==> Staged $OUT/libnode.so ($BEFORE -> $AFTER bytes)"