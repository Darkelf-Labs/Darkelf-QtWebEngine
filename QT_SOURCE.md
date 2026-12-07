# Corresponding Qt / QtWebEngine Source — Darkelf Shadow CE 7.1.5

Darkelf Shadow CE 7.1.5 uses Qt/PySide6 6.12.1 and a customized, Rust-enabled QtWebEngine 6.140.0 engine incorporating Chromium 140.0.7339.264 for macOS Apple Silicon ARM64.

## Source Components

| Component | Version |
|---|---|
| Darkelf Shadow CE | 7.1.5 |
| Qt SDK | 6.12.1 |
| Qt Runtime | 6.12.1 |
| PySide6 | 6.12.1 |
| Shiboken6 | 6.12.1 |
| QtWebEngine | 6.140.0 |
| Chromium | 140.0.7339.264 |
| Rust | 1.100.1 |
| Bindgen | 0.73.2 |
| Python | 3.14.8 |
| Nuitka | 4.1.3 |
| Architecture | macOS ARM64 |

## Obtain Corresponding Source

The reference build uses the following QtWebEngine source directory:

`qtwebengine-everywhere-src-6.140.0`

Upstream source resources:

- [Qt Source Archives](https://download.qt.io/archive/qt/)
- [QtWebEngine Repository](https://github.com/qt/qtwebengine)
- [Qt for Python](https://github.com/qtproject/pyside-pyside-setup)
- [Chromium Source](https://chromium.googlesource.com/chromium/src/)
- [Rust Source](https://github.com/rust-lang/rust)
- [Rust Bindgen](https://github.com/rust-lang/rust-bindgen)

The exact QtWebEngine source distribution must correspond to the distributed engine. Arbitrary upstream revisions are not interchangeable.

Chromium, FFmpeg, Skia, and bundled Rust dependencies must match the versions included in the corresponding QtWebEngine source tree.

## Darkelf Modifications

The Darkelf QtWebEngine repository maintains custom source patches, build configuration, and verification tooling.

The existing patch series includes:

1. `patches/001-darkelf-macos-touchid.patch`
2. `patches/002-darkelf-icloud-webauthn.patch`
3. `patches/003-darkelf-native-webgl.patch`

Each patch must be compared against the actual 7.1.5 compiled source tree before being identified as part of the current release.

Older patches targeting QtWebEngine 6.11.2 or 6.12.0 must not be assumed compatible with QtWebEngine 6.140.0.

### Native WebAuthn Integration

The current release uses the dedicated Keychain access group:

`C7352X2Z2S.com.darkelfbrowser.shadow.webauthn`

The corresponding C++ modifications and macOS signing entitlements must use matching values.

Darkelf Shadow CE supports local, device-bound passkeys and native macOS Touch ID. Cloud-based passkey synchronization is not provided.

## Native Rust Source Integration

Darkelf QtWebEngine uses the native Rust build infrastructure provided by QtWebEngine and Chromium.

Rust components identified within the distributed engine include:

- PNG
- Skrifa
- Read Fonts
- Font Types
- Serde JSON Lenient
- Skia Rust integration
- Skia C++/Rust interoperability
- Temporal RS
- Temporal CAPI
- ICU Calendar
- ICU Locale
- Adler2
- CRC32Fast
- Hashbrown
- Bytemuck

The corresponding source includes the applicable bundled Rust crate sources, build definitions, dependency metadata, and license notices.

Native Rust integration is enabled through build configuration rather than requiring a separate Darkelf Rust source patch.

## Reference Build Configuration

| Build Option | Value |
|---|---|
| `enable_rust` | true |
| `enable_rust_cxx` | true |
| `enable_rust_png` | true |
| `v8_enable_temporal_support` | true |
| `use_adler2` | true |
| `pdf_enable_fontations` | false |
| `toolchain_supports_rust_thin_lto` | false |
| `enable_webrtc` | false |
| `proprietary_codecs` | true |
| `ffmpeg_branding` | Chrome |
| `target_cpu` | arm64 |

See [BUILDING.md](BUILDING.md) for configuration, compilation, staging, and verification instructions.

## Build Verification

The Darkelf Shadow CE 7.1.5 reference build produced:

- 182 Rust library artifacts.
- 12,886 Rust-related symbol matches within QtWebEngineCore.
- Native ARM64 Mach-O browser engine.
- Verified Rust PNG and Temporal build configuration.
- Verified application code signing and notarization.

These results establish evidence of native Rust integration but do not independently establish exact source equivalence or reproducibility.

## Release Provenance

The corresponding-source records for each distributed release should include:

- Exact upstream source archive URLs.
- SHA-256 source archive checksums.
- Upstream source revisions.
- Darkelf patch repository commit.
- All local source modifications.
- Chromium and FFmpeg source revisions.
- Rust dependency versions and license information.
- Compiler, SDK, and deployment target information.
- CMake and Chromium GN build configuration.
- Applicable build and installation scripts.
- Applicable third-party copyright and license notices.

### Current Verification Status

| Item | Status |
|---|---|
| Distributed ARM64 engine | Verified |
| Native Rust integration | Verified |
| Chromium build configuration | Verified |
| Source archive checksums | Pending documentation |
| Exact upstream source revisions | Pending documentation |
| Published patch equivalence | Pending validation |
| Independent build reproduction | Pending validation |

## Licensing

Darkelf-specific original modifications and build tooling are distributed under LGPL-3.0 unless otherwise indicated.

Qt, QtWebEngine, Chromium, FFmpeg, Rust libraries, and other third-party components retain their respective upstream licenses and copyright notices.

Applicable corresponding source, modifications, build scripts, and required installation information must be made available in accordance with the relevant licenses.

See:

- [LICENSE.md](LICENSE.md)
- [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md)
- [QT_RELINKING.md](QT_RELINKING.md)
- [BUILDING.md](BUILDING.md)

## Project Repositories

- [Darkelf QtWebEngine](https://github.com/Darkelf-Labs/Darkelf-QtWebEngine)
- [Darkelf Shadow CE](https://github.com/Darkelf-Labs/Darkelf-Shadow-CE)
- [Darkelf Shadow Releases](https://github.com/Darkelf-Labs/Darkelf-Shadow-CE/releases)

---

**Copyright © Darkelf Labs and contributors.**

*Native Rust integration. Transparent source modifications. Customized Chromium technology.*
