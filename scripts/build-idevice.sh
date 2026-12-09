#!/usr/bin/env bash
# Builds the idevice C library for physical iPhones into Vendor/idevice.
set -euo pipefail

IDEVICE_COMMIT="49e95846aede47a819177fcd51fcfbf92f1087a1"
TARGET="aarch64-apple-ios"

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
SOURCE="$ROOT/Vendor/.idevice-src"
OUTPUT="$ROOT/Vendor/idevice"

# Homebrew installs rustup without linking cargo into the PATH.
if [ -d /opt/homebrew/opt/rustup/bin ]; then
  export PATH="/opt/homebrew/opt/rustup/bin:$PATH"
fi

if [ ! -d "$SOURCE/.git" ]; then
  git clone --quiet https://github.com/jkcoxson/idevice.git "$SOURCE"
fi
git -C "$SOURCE" fetch --quiet origin
git -C "$SOURCE" checkout --quiet "$IDEVICE_COMMIT"

rustup target add "$TARGET"
# Without these, Rust targets iOS 10 and the crypto code fails to link.
export IPHONEOS_DEPLOYMENT_TARGET=17.0
export BINDGEN_EXTRA_CLANG_ARGS="--sysroot=$(xcrun --sdk iphoneos --show-sdk-path)"
(cd "$SOURCE/ffi" && cargo build --release --target "$TARGET")

mkdir -p "$OUTPUT/include" "$OUTPUT/lib"
cp "$SOURCE/ffi/idevice.h" "$OUTPUT/include/"
cp "$SOURCE/target/$TARGET/release/libidevice_ffi.a" "$OUTPUT/lib/"
cp "$SOURCE/LICENSE.txt" "$OUTPUT/LICENSE-idevice.txt"

echo "idevice ready in $OUTPUT"
