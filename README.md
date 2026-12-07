# 🦀 Darkelf QtWebEngine 6.140.0 — Rust-Enabled Chromium Engine

Custom **QtWebEngine 6.140.0 / Chromium 140.0.7339.264 ARM64** integration for **Darkelf Shadow CE 7.1.5**, featuring native Rust integration, macOS Touch ID, WebAuthn/FIDO2, local passkeys, and customized browser security capabilities.

## What's New in Darkelf Shadow CE 7.1.5

- Native Rust integration using Rust 1.100.1.
- Updated Chromium to 140.0.7339.264.
- Qt, PySide6, and Shiboken6 6.12.1 integration.
- Rust-based PNG decoding and font processing.
- Native C++/Rust interoperability.
- Rust-based JSON, Temporal, and internationalization components.
- Native Apple Silicon ARM64 compilation.
- Dedicated macOS Keychain access group for local passkeys.
- Native WebAuthn/FIDO2 and Touch ID authentication.
- Build-level WebRTC disablement.
- Proprietary media codec support.
- Chromium renderer sandbox architecture.
- Developer ID signing, Hardened Runtime, and Apple notarization workflow.

## 🦀 Native Rust Integration

Darkelf QtWebEngine incorporates Rust components directly into its customized Chromium engine, improving memory safety within selected processing paths.

| Rust Component | Function |
|---|---|
| PNG | Image decoding |
| Skrifa | Font and glyph processing |
| Read Fonts | OpenType font parsing |
| Font Types | Binary font structures |
| Serde JSON Lenient | JSON parsing |
| Skia Rust | Graphics engine integration |
| Skia C++/Rust Bridge | Native interoperability |
| Temporal RS | Date and time processing |
| Temporal CAPI | Native Temporal interface |
| ICU Calendar | International calendar processing |
| ICU Locale | Language and locale processing |
| Adler2 | Adler-32 checksums |
| CRC32Fast | CRC32 checksums |
| Hashbrown | Hash-table operations |
| Bytemuck | Binary data conversions |

### Chromium Build Configuration

| Feature | Status |
|---|---|
| `enable_rust` | Enabled |
| `enable_rust_cxx` | Enabled |
| `enable_rust_png` | Enabled |
| `v8_enable_temporal_support` | Enabled |
| `use_adler2` | Enabled |
| `pdf_enable_fontations` | Disabled |
| `toolchain_supports_rust_thin_lto` | Disabled |
| `enable_webrtc` | Disabled |
| `proprietary_codecs` | Enabled |
| `ffmpeg_branding` | Chrome |
| Target architecture | ARM64 |

### Rust Integration Verification

- 182 Rust library artifacts generated during engine compilation.
- 12,886 Rust-related symbol matches verified in the distributed QtWebEngineCore binary.
- Native ARM64 Mach-O framework verified directly from the release DMG.
- Rust component symbol counts retained following application rebuilding.

Rust integration does not make the entire Chromium engine memory-safe. Darkelf remains a hybrid Python, C++, and Rust architecture.

## 🔐 Native WebAuthn and Touch ID

Darkelf's custom QtWebEngine integration addresses Chromium platform-authenticator configuration within Qt's `WebAuthenticationDelegateQt`.

Without appropriate Touch ID configuration, Chromium's default `GetTouchIdAuthenticatorConfig()` implementation may return `std::nullopt`, preventing websites from detecting an available platform authenticator.

Darkelf's custom integration provides the configuration required for native macOS Touch ID and local passkey authentication.

### Design

- **Keychain access group:** `C7352X2Z2S.com.darkelfbrowser.shadow.webauthn`
- Persistent, randomly generated 32-byte profile metadata secret.
- Secret stored as hexadecimal data in `.darkelf-webauthn-secret`.
- Owner-restricted file permissions.
- Off-the-record profiles excluded from persistent Touch ID credential creation.
- Matching macOS Keychain signing entitlements.
- Local, device-bound passkey storage.

Darkelf does not provide cloud-based passkey synchronization or a traditional password vault.

## 🛡️ Engine Security and Privacy

- Native Rust memory-safety improvements within selected components.
- Chromium renderer sandbox architecture.
- Build-level WebRTC disablement.
- Native WebAuthn/FIDO2 authentication.
- Dedicated macOS Keychain integration.
- macOS Hardened Runtime.
- Native hardware-accelerated graphics through Qt's existing GPU architecture.

Darkelf Shadow CE additionally provides application-level Sentinel content filtering, Script Shield, canvas fingerprinting protection, and independent JavaScript controls.

No browser guarantees complete anonymity or protection against every security vulnerability.

## ⚙️ Technology Stack

| Component | Version |
|---|---|
| Darkelf Shadow CE | 7.1.5 |
| Custom QtWebEngine | 6.140.0 |
| Chromium | 140.0.7339.264 |
| Qt SDK | 6.12.1 |
| Qt Runtime | 6.12.1 |
| PySide6 | 6.12.1 |
| Shiboken6 | 6.12.1 |
| Rust | 1.100.1 |
| Bindgen | 0.73.2 |
| Python | 3.14.8 |
| Nuitka | 4.1.3 |
| Architecture | macOS ARM64 |
| Engine languages | C++ / Rust |

## 🔧 Build Requirements

- Apple Silicon Mac.
- Xcode and macOS SDK.
- Qt 6.12.1 development SDK.
- QtWebEngine 6.140.0 corresponding source.
- Rust 1.100.1.
- Bindgen 0.73.2.
- libClang.
- CMake and Ninja.
- Node.js.
- Python and required QtWebEngine build dependencies.

### Apply Darkelf Patches

Obtain the corresponding QtWebEngine source tree:

`qtwebengine-everywhere-src-6.140.0`

Darkelf-specific patches must be validated against this exact source version before application.

Do not assume patches targeting QtWebEngine 6.11.2 or 6.12.0 remain compatible.

### Configure Rust-Enabled QtWebEngine

The release configuration uses QtWebEngine's native Rust build infrastructure:

```bash
"$QT_PREFIX/bin/qt-configure-module" "$SRC" \
  -webengine-proprietary-codecs \
  -no-webengine-webrtc \
  -- \
  -DCMAKE_OSX_ARCHITECTURES=arm64 \
  -DCMAKE_BUILD_TYPE=Release \
  -DFEATURE_webengine_rust_build=ON \
  -DQWERustc_EXECUTABLE="$RUSTC_REAL" \
  -DQWEBindgen_EXECUTABLE="$BINDGEN_REAL"
```

Build using conservative parallelism on memory-constrained Apple Silicon systems:

```bash
ulimit -n 65536
cmake --build . --parallel 2
```

Stage the resulting frameworks separately before integrating them into the Darkelf Shadow application.

Proprietary codec support does not automatically provide DRM or Widevine functionality.

## 🔍 Engine Verification

Verify the packaged framework directly:

```bash
APP="/Applications/Darkelf Shadow.app"

ENGINE="$APP/Contents/Frameworks/PySide6/Qt/lib/QtWebEngineCore.framework/Versions/A/QtWebEngineCore"

file "$ENGINE"
```

Expected architecture:

```text
Mach-O 64-bit dynamically linked shared library arm64
```

Verify native Rust integration:

```bash
nm "$ENGINE" 2>/dev/null | \
grep -Ei 'rust|skrifa|read_fonts|serde_json|cxxbridge' | wc -l
```

Reference result for Darkelf Shadow CE 7.1.5:

```text
12886
```

Symbol counts may vary between builds and do not independently establish runtime execution of every component.

## 🍎 Signing and Distribution

The macOS release workflow includes:

- Developer ID Application signing.
- Hardened Runtime.
- Matching WebAuthn and Keychain entitlements.
- Nested framework and helper application signing.
- Apple notarization and stapling.
- Gatekeeper validation.
- Signed DMG distribution.
- SHA-256 release integrity verification.

The Keychain access group must match the value compiled into the C++ WebAuthn integration.

Do not modify signed frameworks without re-signing the affected application bundle.

## Darkelf Shadow Integration

The independently compiled Rust-enabled QtWebEngine framework replaces the standard bundled QtWebEngineCore framework during native macOS release packaging.

Users do not need to install Rust, Python, Qt, or Nuitka separately.

Standard PyPI distributions using stock PySide6 packages do not automatically include Darkelf's customized engine capabilities.

## 📄 Licensing

Darkelf-specific original modifications and build tooling are licensed under **LGPL-3.0**, unless otherwise indicated.

Qt, Chromium, FFmpeg, Rust libraries, and other third-party components retain their respective upstream licenses and copyright notices.

H.264/AVC patent licensing remains separate from applicable open-source licensing requirements.

See:

- `LICENSE.md`
- `THIRD_PARTY_NOTICES.md`
- `QT_SOURCE.md`
- `QT_RELINKING.md`

## Repository Status

**Current engine target:** QtWebEngine 6.140.0  
**Current Chromium version:** 140.0.7339.264  
**Current application release:** Darkelf Shadow CE 7.1.5  
**Native Rust integration:** Verified  
**Platform:** macOS Apple Silicon ARM64

The distributed engine has been verified. Repository patches, corresponding-source manifests, build scripts, and signing references must be synchronized with the actual 7.1.5 build before claiming complete build reproducibility.

## 🔗 Project Links

- [Darkelf Labs](https://github.com/Darkelf-Labs)
- [Darkelf QtWebEngine](https://github.com/Darkelf-Labs/Darkelf-QtWebEngine)
- [Darkelf Shadow CE](https://github.com/Darkelf-Labs/Darkelf-Shadow-CE)
- [Darkelf Shadow Releases](https://github.com/Darkelf-Labs/Darkelf-Shadow-CE/releases)

---

**Developed by Darkelf Labs.**

*Native Rust integration. Customized Chromium technology. Privacy-focused browsing. Native macOS integration.*
