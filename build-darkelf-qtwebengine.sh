
#!/bin/zsh
set -euo pipefail

# Darkelf QtWebEngine 6.140.0
# Chromium 140.0.7339.264
# Darkelf Shadow CE 7.1.5
# Native Rust / Apple Silicon ARM64

SRC="${1:-$HOME/Desktop/qtwebengine-everywhere-src-6.140.0}"
BUILD="${2:-$HOME/Desktop/darkelf-qtwebengine-rust-build}"

QT_PREFIX="${QT_PREFIX:-}"
STAGE="${STAGE:-$HOME/Desktop/darkelf-qtwebengine-rust-stage}"
JOBS="${JOBS:-2}"
COMPILE="${COMPILE:-1}"
INSTALL="${INSTALL:-1}"

QT_VERSION="6.12.1"
ENGINE_VERSION="6.140.0"
RUST_VERSION="1.100.1"
BINDGEN_VERSION="0.73.2"

fail() {
    print -u2 -- "ERROR: $*"
    exit 1
}

info() {
    print -- "==> $*"
}

# --------------------------------------------------
# Platform validation
# --------------------------------------------------

[[ "$(uname -s)" == "Darwin" ]] \
    || fail "macOS is required."

[[ "$(uname -m)" == "arm64" ]] \
    || fail "Native Apple Silicon ARM64 is required."

[[ -d "$SRC/src/3rdparty/chromium" ]] \
    || fail "Missing Chromium source tree."

[[ -n "$QT_PREFIX" ]] \
    || fail "Set QT_PREFIX to your Qt 6.12.1 SDK."

[[ -x "$QT_PREFIX/bin/qt-configure-module" ]] \
    || fail "Missing Qt configure executable."

[[ -x "$QT_PREFIX/bin/qtpaths6" ]] \
    || fail "Missing qtpaths6."

[[ "$("$QT_PREFIX/bin/qtpaths6" --query QT_VERSION)" == "$QT_VERSION" ]] \
    || fail "Qt SDK version mismatch."

[[ "$JOBS" == <1-2> ]] \
    || fail "JOBS must be 1 or 2."

# --------------------------------------------------
# Dependency validation
# --------------------------------------------------

for tool in cmake ninja rustc cargo bindgen python3 node; do
    command -v "$tool" >/dev/null \
        || fail "Missing dependency: $tool"
done

NINJA="$(command -v ninja)"

RUST_SYSROOT="$(rustc --print sysroot)"
RUSTC_REAL="$RUST_SYSROOT/bin/rustc"

BINDGEN_REAL="$(python3 -c \
    'import os, shutil; print(os.path.realpath(shutil.which("bindgen")))')"

[[ -x "$RUSTC_REAL" ]] \
    || fail "Rust compiler not found."

[[ -x "$BINDGEN_REAL" ]] \
    || fail "Bindgen executable not found."

[[ "$("$RUSTC_REAL" --version)" == "rustc $RUST_VERSION "* ]] \
    || fail "Expected Rust $RUST_VERSION."

[[ "$("$BINDGEN_REAL" --version)" == "bindgen $BINDGEN_VERSION" ]] \
    || fail "Expected Bindgen $BINDGEN_VERSION."

export LIBCLANG_PATH="${LIBCLANG_PATH:-$(xcode-select -p)/Toolchains/XcodeDefault.xctoolchain/usr/lib}"

[[ -f "$LIBCLANG_PATH/libclang.dylib" ]] \
    || fail "libClang not found."

python3 -c "import html5lib, spdx_tools" \
    || fail "Install html5lib and spdx-tools."

# --------------------------------------------------
# Darkelf WebAuthn validation
# --------------------------------------------------

WEBAUTHN_SRC="$SRC/src/core/authenticator_request_client_delegate_qt.cpp"

KEYCHAIN_GROUP="C7352X2Z2S.com.darkelfbrowser.shadow.webauthn"

grep -Fq "kDarkelfWebAuthnKeychainAccessGroup" "$WEBAUTHN_SRC" \
    || fail "Darkelf WebAuthn patch missing."

grep -Fq "$KEYCHAIN_GROUP" "$WEBAUTHN_SRC" \
    || fail "Darkelf Keychain access group mismatch."

grep -Fq ".darkelf-webauthn-secret" "$WEBAUTHN_SRC" \
    || fail "Darkelf WebAuthn metadata configuration missing."

# --------------------------------------------------
# Build environment
# --------------------------------------------------

ulimit -n 65536 \
    || fail "Unable to increase open-file limit."

[[ ! -L "$BUILD" && ! -L "$STAGE" ]] \
    || fail "Build and staging directories cannot be symlinks."

mkdir -p "$BUILD"

SRC="$(cd "$SRC" && pwd -P)"
BUILD="$(cd "$BUILD" && pwd -P)"
QT_PREFIX="$(cd "$QT_PREFIX" && pwd -P)"

[[ "$BUILD" != "$SRC" && "$BUILD" != "$QT_PREFIX" ]] \
    || fail "Build directory must be separate."

if [[ -f "$BUILD/CMakeCache.txt" ]]; then
    grep -Fqx "CMAKE_HOME_DIRECTORY:INTERNAL=$SRC" \
        "$BUILD/CMakeCache.txt" \
        || fail "Existing build source mismatch."

    grep -Fqx "CMAKE_INSTALL_PREFIX:PATH=$QT_PREFIX" \
        "$BUILD/CMakeCache.txt" \
        || fail "Existing Qt SDK mismatch."
fi

info "Darkelf QtWebEngine $ENGINE_VERSION"
info "Qt SDK: $QT_VERSION"
info "Rust: $RUST_VERSION"
info "Bindgen: $BINDGEN_VERSION"
info "Architecture: ARM64"
info "Source: $SRC"
info "Build: $BUILD"
info "Staging: $STAGE"
info "Parallel jobs: $JOBS"

# --------------------------------------------------
# Configure QtWebEngine
# --------------------------------------------------

cd "$BUILD"

"$QT_PREFIX/bin/qt-configure-module" "$SRC" \
    -webengine-proprietary-codecs \
    -no-webengine-webrtc \
    -- \
    -DCMAKE_OSX_ARCHITECTURES=arm64 \
    -DCMAKE_BUILD_TYPE=Release \
    -DCMAKE_MAKE_PROGRAM="$NINJA" \
    -DFEATURE_webengine_rust_build=ON \
    -DQWERustc_EXECUTABLE="$RUSTC_REAL" \
    -DQWEBindgen_EXECUTABLE="$BINDGEN_REAL"

grep -Eq '^QT_FEATURE_webengine_rust_build:INTERNAL=ON$' \
    "$BUILD/CMakeCache.txt" \
    || fail "Native Rust integration is not enabled."

info "Rust configuration verified."

if [[ "$COMPILE" != "1" ]]; then
    info "Configuration completed without compilation."
    exit 0
fi

# --------------------------------------------------
# Compile
# --------------------------------------------------

info "Compiling Darkelf QtWebEngine."

caffeinate -i cmake --build "$BUILD" --parallel "$JOBS"

# --------------------------------------------------
# Verify effective Chromium configuration
# --------------------------------------------------

GN="$BUILD/install/bin/gn"
OUT="$BUILD/src/core/Release/arm64"
CHROMIUM_SRC="$SRC/src/3rdparty/chromium"

[[ -x "$GN" ]] || fail "GN executable missing."
[[ -f "$OUT/args.gn" ]] || fail "Chromium GN configuration missing."

verify_flag() {
    local flag="$1"
    local expected="$2"
    local result

    result="$("$GN" args "$OUT" \
        --root="$CHROMIUM_SRC" \
        --list="$flag" --short)"

    print -- "$result"

    print -- "$result" | grep -Fqx "$flag = $expected" \
        || fail "Unexpected GN configuration: $flag"
}

verify_flag enable_rust true
verify_flag enable_rust_cxx true
verify_flag enable_rust_png true
verify_flag v8_enable_temporal_support true
verify_flag use_adler2 true
verify_flag pdf_enable_fontations false
verify_flag toolchain_supports_rust_thin_lto false
verify_flag enable_webrtc false
verify_flag proprietary_codecs true
verify_flag ffmpeg_branding '"Chrome"'
verify_flag target_cpu '"arm64"'

info "Chromium feature configuration verified."

# --------------------------------------------------
# Verify compiled engine
# --------------------------------------------------

ENGINE="$BUILD/lib/QtWebEngineCore.framework/Versions/A/QtWebEngineCore"

[[ -f "$ENGINE" ]] \
    || fail "Compiled QtWebEngineCore binary missing."

[[ "$(lipo -archs "$ENGINE")" == "arm64" ]] \
    || fail "Engine is not ARM64-only."

SYMBOLS="$BUILD/darkelf-rust-symbols.txt"

nm "$ENGINE" > "$SYMBOLS" 2>/dev/null \
    || fail "Unable to inspect engine symbols."

for crate in skrifa read_fonts serde_json_lenient temporal_rs; do
    grep -Eq "[[:space:]][tT][[:space:]].*$crate" "$SYMBOLS" \
        || fail "Expected defined Rust symbols missing: $crate"
done

info "Native Rust symbols verified."

RUST_LIBRARIES="$(find "$OUT" -type f -name '*.rlib' | wc -l | tr -d ' ')"

RUST_SYMBOLS="$(grep -Eic \
    'rust|skrifa|read_fonts|serde_json|cxxbridge' \
    "$SYMBOLS" || true)"

info "Rust library artifacts: $RUST_LIBRARIES"
info "Rust-related symbol matches: $RUST_SYMBOLS"

file "$ENGINE"
otool -L "$ENGINE"

# --------------------------------------------------
# Stage frameworks without replacing Qt SDK
# --------------------------------------------------

if [[ "$INSTALL" == "1" ]]; then

    mkdir -p "$STAGE"
    STAGE="$(cd "$STAGE" && pwd -P)"

    [[ "$STAGE" != "/" ]] \
        || fail "Invalid staging directory."

    [[ "$STAGE" != "$QT_PREFIX" && "$STAGE" != "$SRC" && "$STAGE" != "$BUILD" ]] \
        || fail "Staging directory must be separate."

    info "Installing into staging directory."

    DESTDIR="$STAGE" cmake --install "$BUILD"

    STAGED_ENGINE="$STAGE$QT_PREFIX/lib/QtWebEngineCore.framework/Versions/A/QtWebEngineCore"

    [[ -f "$STAGED_ENGINE" ]] \
        || fail "Staged QtWebEngineCore missing."

    [[ "$(lipo -archs "$STAGED_ENGINE")" == "arm64" ]] \
        || fail "Staged engine architecture mismatch."

    info "Staged engine: $STAGED_ENGINE"

else
    info "Compilation completed without staging."
fi

# --------------------------------------------------
# Final report
# --------------------------------------------------

print ""
print "============================================"
print " Darkelf QtWebEngine Build Completed"
print "============================================"
print " QtWebEngine:     $ENGINE_VERSION"
print " Qt SDK:          $QT_VERSION"
print " Architecture:    ARM64"
print " Rust:            $RUST_VERSION"
print " Rust PNG:        Enabled"
print " Rust/C++:        Enabled"
print " Temporal:        Enabled"
print " WebRTC:          Disabled"
print " PDF Fontations:  Disabled"
print " Proprietary:     Enabled"
print " Rust libraries:  $RUST_LIBRARIES"
print " Symbol matches:  $RUST_SYMBOLS"
print "============================================"
print ""
print "Original Qt SDK retained."
print "Application packaging and signing are separate."
