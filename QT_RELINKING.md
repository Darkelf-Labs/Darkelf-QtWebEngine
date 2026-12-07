# Replacing LGPL Qt Libraries in Darkelf Shadow CE 7.1.5

Darkelf Shadow CE 7.1.5 uses dynamically linked Qt/PySide6 6.12.1 and a customized, Rust-enabled QtWebEngine 6.140.0 engine incorporating Chromium 140.0.7339.264 on macOS Apple Silicon ARM64.

This document describes the intended procedure for replacing applicable LGPL-covered Qt libraries with compatible modified versions.

## Library Configuration

| Component | Version |
|---|---|
| Qt Runtime | 6.12.1 |
| PySide6 | 6.12.1 |
| Shiboken6 | 6.12.1 |
| QtWebEngine | 6.140.0 |
| Chromium | 140.0.7339.264 |
| Rust | 1.100.1 |
| Architecture | macOS ARM64 |
| Linking | Dynamic Qt frameworks |

## 1. Obtain Corresponding Source

Obtain the corresponding Qt and QtWebEngine sources, Darkelf modifications, and build configuration described in [QT_SOURCE.md](QT_SOURCE.md).

Build replacement libraries using compatible:

- Qt versions and ABI.
- ARM64 architecture.
- macOS deployment target.
- Compiler and SDK configuration.
- Framework dependencies.
- Chromium and Rust build settings.

See [BUILDING.md](BUILDING.md) for the reference build procedure.

## 2. Prepare a Working Copy

Preserve the original signed DMG and application.

Create a separate working copy:

```bash
ditto "/Applications/Darkelf Shadow.app" \
"$HOME/Desktop/Darkelf Shadow Modified.app"
```

Define the working application path:

```bash
APP="$HOME/Desktop/Darkelf Shadow Modified.app"

QT_LIB="$APP/Contents/Frameworks/PySide6/Qt/lib"

FW="$QT_LIB/QtWebEngineCore.framework"
```

Locate the embedded frameworks and helper applications:

```bash
find "$APP/Contents" \
  \( -name 'QtWebEngine*.framework' \
  -o -name 'QtWebEngineProcess.app' \) -print
```

## 3. Replace Compatible Qt Frameworks

Replace the applicable Qt frameworks in the working application with interface-compatible modified versions.

Preserve:

- Versioned framework directory structures.
- Symbolic links.
- Framework resources.
- QtWebEngineProcess helper applications.
- Chromium resource files.
- V8 snapshot files.
- Runtime library paths.
- Compatible companion frameworks.

Do not mix incompatible Qt or QtWebEngine versions.

Rust components compiled into QtWebEngineCore are replaced as part of the rebuilt framework. A separate Rust runtime installation is not normally required.

## 4. Verify Replacement Libraries

```bash
ENGINE="$FW/Versions/A/QtWebEngineCore"

file "$ENGINE"
lipo -archs "$ENGINE"
otool -L "$ENGINE"
```

The reference distribution uses native ARM64 libraries.

Inspect Rust-related symbols where available:

```bash
nm "$ENGINE" 2>/dev/null | \
grep -Ei 'rust|skrifa|read_fonts|serde_json|cxxbridge' | wc -l
```

The original 7.1.5 engine contains 12,886 matching symbols. Modified builds may produce different results.

Identical symbol counts are not required for a compatible modified library.

## 5. Code Signing

Replacing embedded frameworks invalidates the original application signature and may invalidate its notarization status.

Modified applications must be signed appropriately before execution.

The signing procedure should account for:

- Nested Qt frameworks.
- QtWebEngineProcess helper applications.
- Embedded dynamic libraries.
- Main application executable.
- Application bundle.
- Required runtime entitlements.

Sign nested components before signing the outer application bundle.

Users may use an appropriate local signing identity for their modified application, subject to macOS security and entitlement requirements.

The original Darkelf Labs signing identity is not required for ordinary library modification and replacement.

## 6. WebAuthn and Touch ID Considerations

The official Darkelf Shadow CE 7.1.5 release uses the dedicated Keychain access group:

`C7352X2Z2S.com.darkelfbrowser.shadow.webauthn`

Independently signed applications may not have authorization to access this group.

Developers testing modified WebAuthn implementations may need to configure:

- Their own authorized Keychain access group.
- Matching C++ WebAuthn configuration.
- Appropriate signing entitlements.
- Applicable Apple provisioning requirements.

Existing Darkelf passkeys may not be accessible from independently signed applications.

Failure to access the original Keychain group does not necessarily indicate that library replacement or relinking has failed.

## 7. Runtime Validation

After replacing and signing the libraries, verify:

- Application startup.
- Website navigation.
- PNG image rendering.
- Font rendering.
- JavaScript execution.
- WebGL and hardware acceleration.
- Media playback.
- Renderer sandbox initialization.
- Rust-enabled functionality, where applicable.
- WebAuthn and Touch ID, where authorized.

Verify application signatures:

```bash
codesign --verify --deep --strict --verbose=2 "$APP"
```

Official Developer ID notarization is not automatically transferred to modified applications.

## 8. User Modification Rights

Nothing in Darkelf's distribution terms is intended to restrict rights granted by the applicable LGPL licenses, including modification of LGPL-covered libraries and reverse engineering for debugging such modifications.

Applicable corresponding source, build scripts, relinking mechanisms, and installation information must be provided as required by the relevant licenses.

Qt, Chromium, FFmpeg, Rust libraries, and other bundled components retain their respective upstream licenses.

## 9. Verification Status

The official Darkelf Shadow CE 7.1.5 distribution has been verified for native ARM64 architecture, Rust integration, application signing, and notarization.

Independent end-to-end library replacement and execution using this documented procedure remain subject to validation.

## Related Documentation

- [BUILDING.md](BUILDING.md)
- [QT_SOURCE.md](QT_SOURCE.md)
- [LICENSE.md](LICENSE.md)
- [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md)

---

**Copyright © Darkelf Labs and contributors.**

*Open-source compliance. User modification rights. Transparent engine integration.*
