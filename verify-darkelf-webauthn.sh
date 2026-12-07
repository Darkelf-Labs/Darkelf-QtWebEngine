
#!/bin/zsh
set -euo pipefail

# Darkelf Shadow CE 7.1.5
# QtWebEngine 6.140.0
# Chromium 140.0.7339.264
# Native WebAuthn / Touch ID verification

APP="${1:-/Applications/Darkelf Shadow.app}"

VERSION="7.1.5"
ENGINE_VERSION="6.140.0"
CHROMIUM_VERSION="140.0.7339.264"

GROUP="C7352X2Z2S.com.darkelfbrowser.shadow.webauthn"
ENTITLEMENT="com.apple.developer.web-browser.public-key-credential"

FW="$APP/Contents/Frameworks/PySide6/Qt/lib/QtWebEngineCore.framework"
ENGINE="$FW/Versions/A/QtWebEngineCore"
HELPER="$FW/Helpers/QtWebEngineProcess.app"

fail() {
    print -u2 -- "ERROR: $*"
    exit 1
}

pass() {
    print -- "PASS: $*"
}

warn() {
    print -u2 -- "WARNING: $*"
}

# --------------------------------------------------
# Validate application
# --------------------------------------------------

[[ "$(uname -s)" == "Darwin" ]] \
    || fail "macOS is required."

[[ -d "$APP" ]] \
    || fail "Application not found: $APP"

[[ -f "$ENGINE" ]] \
    || fail "QtWebEngineCore binary missing."

[[ -d "$HELPER" ]] \
    || fail "QtWebEngineProcess helper missing."

print ""
print "============================================"
print " Darkelf WebAuthn Verification"
print "============================================"
print " Darkelf Shadow CE: $VERSION"
print " QtWebEngine:       $ENGINE_VERSION"
print " Chromium:          $CHROMIUM_VERSION"
print " Application:       $APP"
print "============================================"
print ""

# --------------------------------------------------
# Verify application and engine architecture
# --------------------------------------------------

[[ "$(lipo -archs "$ENGINE")" == "arm64" ]] \
    || fail "QtWebEngineCore is not ARM64-only."

pass "Native Apple Silicon ARM64 engine."

# --------------------------------------------------
# Verify code signatures
# --------------------------------------------------

codesign --verify --deep --strict --verbose=2 "$APP" \
    || fail "Application signature verification failed."

pass "Application and nested code signatures."

codesign --verify --strict --verbose=2 "$HELPER" \
    || fail "QtWebEngineProcess signature verification failed."

pass "QtWebEngineProcess signature."

# --------------------------------------------------
# Extract application entitlements
# --------------------------------------------------

TEMP_DIR="$(mktemp -d "${TMPDIR:-/tmp}/darkelf-verify.XXXXXXXX")"

trap 'rm -rf -- "$TEMP_DIR"' EXIT

ENT="$TEMP_DIR/entitlements.plist"
STRINGS="$TEMP_DIR/engine-strings.txt"
SYMBOLS="$TEMP_DIR/engine-symbols.txt"

codesign -d --entitlements :- "$APP" \
    > "$ENT" 2>/dev/null \
    || fail "Unable to extract application entitlements."

plutil -lint "$ENT" >/dev/null \
    || fail "Invalid entitlement property list."

# --------------------------------------------------
# Verify dedicated Keychain access group
# --------------------------------------------------

GROUPS="$(/usr/libexec/PlistBuddy \
    -c 'Print :keychain-access-groups' "$ENT" 2>/dev/null)" \
    || fail "Keychain access groups missing."

print -r -- "$GROUPS" \
    | grep -Eq "^[[:space:]]*${GROUP//./\\.}[[:space:]]*$" \
    || fail "Required Keychain group missing: $GROUP"

pass "Dedicated WebAuthn Keychain access group."

# --------------------------------------------------
# Verify public-key credential entitlement
# --------------------------------------------------

CREDENTIAL_VALUE="$(/usr/libexec/PlistBuddy \
    -c "Print :$ENTITLEMENT" "$ENT" 2>/dev/null || true)"

if [[ "$CREDENTIAL_VALUE" == "true" ]]; then
    pass "Public-key credential entitlement."
else
    warn "Public-key credential entitlement missing or disabled."
    warn "Compare with the official release signing configuration."
fi

# --------------------------------------------------
# Verify compiled WebAuthn configuration
# --------------------------------------------------

strings "$ENGINE" > "$STRINGS"

grep -Fq "$GROUP" "$STRINGS" \
    || fail "Compiled Keychain access group missing."

grep -Fq ".darkelf-webauthn-secret" "$STRINGS" \
    || fail "Compiled WebAuthn metadata marker missing."

pass "Compiled WebAuthn Keychain configuration."
pass "Compiled WebAuthn metadata marker."

# --------------------------------------------------
# Verify native Rust integration
# --------------------------------------------------

if nm "$ENGINE" > "$SYMBOLS" 2>/dev/null; then

    for crate in skrifa read_fonts serde_json_lenient temporal_rs; do

        if grep -Eq "[[:space:]][tT][[:space:]].*$crate" "$SYMBOLS"; then
            pass "Defined Rust symbols: $crate"
        else
            warn "Expected Rust symbols not detected: $crate"
        fi

    done

    RUST_COUNT="$(grep -Eic \
        'rust|skrifa|read_fonts|serde_json|cxxbridge' \
        "$SYMBOLS" || true)"

    print "Rust-related symbol matches: $RUST_COUNT"
    print "Reference 7.1.5 build: 12886"

else

    warn "Unable to inspect Rust symbols."

fi

# --------------------------------------------------
# Verify Hardened Runtime
# --------------------------------------------------

SIGNATURE_INFO="$(codesign -dv --verbose=4 "$APP" 2>&1)"

if print -r -- "$SIGNATURE_INFO" | grep -q 'flags=.*runtime'; then
    pass "macOS Hardened Runtime."
else
    warn "Hardened Runtime flag not detected."
fi

# --------------------------------------------------
# Verify notarization
# --------------------------------------------------

if xcrun stapler validate "$APP"; then
    pass "Stapled Apple notarization ticket."
else
    warn "Stapled notarization ticket could not be validated."
fi

# --------------------------------------------------
# Verify Gatekeeper
# --------------------------------------------------

if spctl --assess --type execute --verbose=2 "$APP"; then
    pass "Gatekeeper assessment."
else
    warn "Gatekeeper assessment did not pass."
fi

# --------------------------------------------------
# Runtime verification instructions
# --------------------------------------------------

print ""
print "============================================"
print " Static Verification Completed"
print "============================================"
print ""
print "Runtime tests still required:"
print ""
print "1. Open a trusted WebAuthn test website."
print "2. Verify platform authenticator availability."
print "3. Register a new local passkey."
print "4. Authenticate using macOS Touch ID."
print "5. Restart Darkelf Shadow."
print "6. Verify the registered passkey remains usable."
print "7. Verify off-the-record profile behavior."
print ""
print "Suggested test website:"
print "https://webauthn.io/"
print ""
print "Static verification does not prove successful"
print "Touch ID authentication or sandbox enforcement."
print ""
print "Darkelf Labs"
