#!/usr/bin/env bash
# Builds the idevice C library for iPhone and simulator into Vendor/IdeviceFFI.xcframework.
set -euo pipefail

IDEVICE_COMMIT="49e95846aede47a819177fcd51fcfbf92f1087a1"

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
SOURCE="$ROOT/Vendor/.idevice-src"
OUTPUT="$ROOT/Vendor/IdeviceFFI.xcframework"

# Homebrew installs rustup without linking cargo into the PATH.
if [ -d /opt/homebrew/opt/rustup/bin ]; then
  export PATH="/opt/homebrew/opt/rustup/bin:$PATH"
fi

if [ ! -d "$SOURCE/.git" ]; then
  git clone --quiet https://github.com/jkcoxson/idevice.git "$SOURCE"
fi
git -C "$SOURCE" fetch --quiet origin
git -C "$SOURCE" checkout --quiet "$IDEVICE_COMMIT"

# Without this, Rust targets iOS 10 and the crypto code fails to link.
export IPHONEOS_DEPLOYMENT_TARGET=17.0

# Compiles idevice for one target, using the matching Apple SDK.
build() {
  local target="$1" sdk="$2"
  rustup target add "$target"
  export BINDGEN_EXTRA_CLANG_ARGS="--sysroot=$(xcrun --sdk "$sdk" --show-sdk-path)"
  (cd "$SOURCE/ffi" && cargo build --release --target "$target")
}
build aarch64-apple-ios iphoneos
build aarch64-apple-ios-sim iphonesimulator

# The module map lets Swift `import IdeviceFFI` and links its system dependencies.
HEADERS="$SOURCE/xcframework-headers"
rm -rf "$HEADERS" "$OUTPUT"
mkdir -p "$HEADERS"
cp "$SOURCE/ffi/idevice.h" "$HEADERS/"
cat > "$HEADERS/module.modulemap" <<'MAP'
module IdeviceFFI {
    header "idevice.h"
    link "iconv"
    link framework "CoreFoundation"
    export *
}
MAP

xcodebuild -create-xcframework \
  -library "$SOURCE/target/aarch64-apple-ios/release/libidevice_ffi.a" -headers "$HEADERS" \
  -library "$SOURCE/target/aarch64-apple-ios-sim/release/libidevice_ffi.a" -headers "$HEADERS" \
  -output "$OUTPUT"

echo "idevice ready in $OUTPUT"
