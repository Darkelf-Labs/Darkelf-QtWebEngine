
#!/bin/zsh
set -euo pipefail

# Darkelf QtWebEngine 6.140.0
# Chromium 140.0.7339.264
# Darkelf Shadow CE 7.1.5
# Source patch application utility

SRC="${1:-$HOME/Desktop/qtwebengine-everywhere-src-6.140.0}"
HERE="$(cd "$(dirname "$0")" && pwd -P)"

ENGINE_VERSION="6.140.0"

KEYCHAIN_GROUP="C7352X2Z2S.com.darkelfbrowser.shadow.webauthn"

PATCHES=(
    "001-darkelf-macos-touchid.patch"
    "002-darkelf-icloud-webauthn.patch"
    "003-darkelf-native-webgl.patch"
)

fail() {
    print -u2 -- "ERROR: $*"
    exit 1
}

info() {
    print -- "==> $*"
}

# --------------------------------------------------
# Validate source tree
# --------------------------------------------------

[[ -d "$SRC/src/core" ]] \
    || fail "QtWebEngine core source missing."

[[ -d "$SRC/src/3rdparty/chromium" ]] \
    || fail "Chromium source missing."

SRC="$(cd "$SRC" && pwd -P)"

[[ "${SRC:t}" == *"$ENGINE_VERSION"* ]] \
    || fail "Expected QtWebEngine $ENGINE_VERSION source directory."

command -v patch >/dev/null \
    || fail "Patch utility is required."

# --------------------------------------------------
# Validate patch files
# --------------------------------------------------

for name in "${PATCHES[@]}"; do
    [[ -s "$HERE/patches/$name" ]] \
        || fail "Missing or empty patch: $name"
done

info "Darkelf QtWebEngine $ENGINE_VERSION"
info "Source: $SRC"
info "Patch directory: $HERE/patches"

print ""
print "WARNING: Apply only patches validated against"
print "the corresponding QtWebEngine 6.140.0 source."
print "Use a backed-up or clean source tree."
print ""

read "CONFIRM?Type YES to continue: "

[[ "$CONFIRM" == "YES" ]] \
    || fail "Patch application cancelled."

cd "$SRC"

# --------------------------------------------------
# Apply patches with strict validation
# --------------------------------------------------

APPLIED=0
SKIPPED=0

for name in "${PATCHES[@]}"; do

    PATCH_FILE="$HERE/patches/$name"

    info "Checking $name"

    if patch -p1 --batch --forward -F 0 \
        --dry-run < "$PATCH_FILE" >/dev/null 2>&1; then

        info "Applying $name"

        patch -p1 --batch --forward -F 0 \
            < "$PATCH_FILE"

        APPLIED=$((APPLIED + 1))

    elif patch -p1 --batch --reverse -F 0 \
        --dry-run < "$PATCH_FILE" >/dev/null 2>&1; then

        info "Already applied: $name"

        SKIPPED=$((SKIPPED + 1))

    else

        print -u2 -- "Patch validation failed: $name"
        print -u2 -- "Check compatibility with QtWebEngine $ENGINE_VERSION."
        print -u2 -- "Earlier patches may already have been applied."

        fail "Stopping without forced patching."

    fi

done

# --------------------------------------------------
# Validate WebAuthn modifications
# --------------------------------------------------

WEBAUTHN_SRC="$SRC/src/core/authenticator_request_client_delegate_qt.cpp"
WEBAUTHN_HEADER="$SRC/src/core/authenticator_request_client_delegate_qt.h"

[[ -f "$WEBAUTHN_SRC" ]] \
    || fail "WebAuthn source file missing."

[[ -f "$WEBAUTHN_HEADER" ]] \
    || fail "WebAuthn header file missing."

grep -Fq "kDarkelfWebAuthnKeychainAccessGroup" "$WEBAUTHN_SRC" \
    || fail "Darkelf WebAuthn configuration missing."

grep -Fq "$KEYCHAIN_GROUP" "$WEBAUTHN_SRC" \
    || fail "Dedicated Keychain access group mismatch."

grep -Fq ".darkelf-webauthn-secret" "$WEBAUTHN_SRC" \
    || fail "WebAuthn metadata secret configuration missing."

grep -Fq "GetTouchIdAuthenticatorConfig" "$WEBAUTHN_SRC" \
    || fail "Touch ID authenticator configuration missing."

grep -Fq "GetTouchIdAuthenticatorConfig" "$WEBAUTHN_HEADER" \
    || fail "Touch ID authenticator declaration missing."

info "WebAuthn source markers verified."

# --------------------------------------------------
# Verify native Rust build infrastructure
# --------------------------------------------------

[[ -d "$SRC/src/3rdparty/chromium/build/rust" ]] \
    || fail "Chromium Rust build infrastructure missing."

[[ -d "$SRC/src/3rdparty/chromium/third_party/rust" ]] \
    || fail "Chromium Rust dependencies missing."

grep -Fq "webengine-rust-build" "$SRC/configure.cmake" \
    || fail "QtWebEngine Rust build feature missing."

info "Native Rust build infrastructure verified."

# --------------------------------------------------
# Final report
# --------------------------------------------------

print ""
print "============================================"
print " Darkelf Source Patch Report"
print "============================================"
print " QtWebEngine:       $ENGINE_VERSION"
print " Patches applied:   $APPLIED"
print " Already applied:   $SKIPPED"
print " WebAuthn markers:  Verified"
print " Keychain group:    Verified"
print " Rust infrastructure: Present"
print "============================================"
print ""
print "Source checks completed."
print "Compilation and runtime verification are still required."
print ""
print "Next: build-darkelf-qtwebengine.sh"
