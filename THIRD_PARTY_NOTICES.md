# Darkelf-QtWebEngine — Third-Party Notices

**Release:** Darkelf Shadow CE 7.1.5  
**Engine:** QtWebEngine 6.140.0  
**Chromium:** 140.0.7339.264  
**Platform:** macOS Apple Silicon ARM64  
**Rust Toolchain:** 1.100.1

## 1. Licensing Overview

Darkelf-QtWebEngine provides Darkelf-specific source patches, build configuration, verification scripts, and tooling for building a customized, Rust-enabled version of Qt WebEngine.

Darkelf-specific original code, patches, scripts, and build tooling are licensed under the **GNU Lesser General Public License version 3.0 (LGPL-3.0)** unless otherwise indicated.

Qt, Qt WebEngine, Chromium, FFmpeg, Skia, Rust, and other third-party components retain their respective copyrights and licenses.

Nothing in the Darkelf-QtWebEngine license replaces, modifies, or supersedes applicable third-party license terms.

## 2. Qt / Qt WebEngine

Darkelf Shadow CE 7.1.5 incorporates:

- Qt 6.12.1
- PySide6 6.12.1
- Shiboken6 6.12.1
- Customized QtWebEngine 6.140.0

Qt is developed by The Qt Company Ltd. and contributors and is available under multiple licensing options.

Darkelf uses and modifies applicable Qt components under their respective open-source licensing terms, including LGPL-3.0 where applicable.

Qt WebEngine incorporates Chromium and numerous additional third-party open-source components.

Project information:

- https://www.qt.io/
- https://doc.qt.io/qt-6/licensing.html
- https://doc.qt.io/qt-6/licenses-used-in-qt.html
- https://github.com/qt/qtwebengine
- https://github.com/qtproject/pyside-pyside-setup

Copyright © The Qt Company Ltd. and other contributors.

## 3. Chromium

Darkelf QtWebEngine 6.140.0 incorporates Chromium 140.0.7339.264.

Chromium includes components distributed under the BSD 3-Clause license and numerous other open-source licenses.

The Darkelf build configuration includes:

- Native Rust integration.
- C++/Rust interoperability.
- Rust PNG decoding.
- Rust-based font processing.
- V8 Temporal support.
- Build-level WebRTC disablement.
- Proprietary media codec support.
- Native ARM64 compilation.

Darkelf modifications do not replace or supersede Chromium's applicable license terms.

Project information:

- https://www.chromium.org/
- https://chromium.googlesource.com/chromium/src/
- https://chromium.googlesource.com/chromium/src/+/main/LICENSE

Copyright © The Chromium Authors and other contributors.

## 4. Rust

Darkelf QtWebEngine uses Rust 1.100.1 and Bindgen 0.73.2 through the native Rust build infrastructure provided by QtWebEngine and Chromium.

The Rust programming language and its standard libraries are generally distributed under MIT and Apache License 2.0 licensing terms, subject to component-specific exceptions and notices.

Individual Rust dependencies retain their respective licenses.

Project information:

- https://www.rust-lang.org/
- https://github.com/rust-lang/rust
- https://github.com/rust-lang/rust-bindgen

Copyright © The Rust Project Developers and contributors.

## 5. Bundled Rust Components

The following Rust components have been identified within the Darkelf Shadow CE 7.1.5 reference engine.

| Component | General Function |
|---|---|
| PNG | PNG image decoding |
| Skrifa | Font and glyph processing |
| Read Fonts | OpenType font parsing |
| Font Types | Binary font structures |
| Serde JSON Lenient | JSON parsing |
| Skia Rust integration | Graphics processing integration |
| Skia C++/Rust Bridge | Native interoperability |
| CXX | C++ and Rust interoperability |
| Temporal RS | Date and time processing |
| Temporal CAPI | Temporal interoperability |
| ICU Calendar | International calendar processing |
| ICU Locale | Locale processing |
| Adler2 | Adler-32 checksums |
| CRC32Fast | CRC32 checksums |
| Hashbrown | Hash-table implementation |
| Bytemuck | Binary data conversion |

These components may be distributed under MIT, Apache-2.0, BSD, Unicode, or other applicable license terms.

The authoritative license for each dependency is determined by the exact bundled source version, including its license files, copyright notices, and dependency metadata.

The table above is a selected component inventory, not an exhaustive software bill of materials or substitute for the required license texts.

The reference build produced 182 Rust library artifacts. This does not necessarily represent 182 unique third-party dependencies.

### Rust Project Resources

- PNG: https://github.com/image-rs/image-png
- Fontations: https://github.com/googlefonts/fontations
- CXX: https://github.com/dtolnay/cxx
- Temporal RS: https://github.com/boa-dev/temporal
- ICU4X: https://github.com/unicode-org/icu4x
- Adler2: https://github.com/oyvindln/adler2
- CRC32Fast: https://github.com/srijs/rust-crc32fast
- Hashbrown: https://github.com/rust-lang/hashbrown
- Bytemuck: https://github.com/Lokathor/bytemuck

These links identify upstream projects. The corresponding Chromium source tree determines the exact revisions and applicable licenses used in the distributed engine.

## 6. Skia and Font Processing

Darkelf QtWebEngine incorporates Skia graphics technology and Rust-based font-processing components.

Skia is an open-source graphics library used by Chromium and includes components distributed under BSD-style and other applicable licenses.

The customized engine includes Rust graphics interoperability and font-processing components associated with the Fontations project.

PDF-specific Fontations support is disabled in the reference build. This does not exclude other Rust-based font-processing components from the engine.

Project information:

- https://skia.org/
- https://github.com/google/skia
- https://github.com/googlefonts/fontations

Copyright © Google LLC and respective contributors.

## 7. Unicode and Internationalization

Darkelf QtWebEngine incorporates internationalization components through Chromium, ICU, and bundled Rust dependencies.

These components support locale handling, calendar calculations, and related internationalization functionality.

Applicable Unicode license terms and third-party copyright notices must be retained.

Project information:

- https://www.unicode.org/
- https://icu.unicode.org/
- https://github.com/unicode-org/icu4x
- https://www.unicode.org/license.txt

Copyright © Unicode, Inc. and respective contributors, as applicable.

## 8. FFmpeg

Qt WebEngine and Chromium incorporate FFmpeg components for media functionality.

FFmpeg is primarily distributed under LGPL-2.1-or-later, with certain optional components and configurations subject to different licensing terms.

The Darkelf reference build enables:

- Chromium proprietary codec support.
- FFmpeg Chrome branding.
- H.264/AVC-related playback capabilities.

The applicable FFmpeg licensing obligations depend on the exact compiled configuration.

Enabling proprietary codecs does not automatically provide DRM or Widevine functionality.

Project information:

- https://ffmpeg.org/
- https://ffmpeg.org/legal.html

Copyright © FFmpeg developers and contributors.

## 9. H.264 / AVC Patent Considerations

H.264/AVC is a standardized media format that may be covered by patents or other intellectual-property rights in certain jurisdictions.

The presence of H.264/AVC functionality does not itself grant users, builders, or distributors a patent license.

Patent licensing obligations remain separate from the open-source licenses governing Darkelf, Qt, Chromium, FFmpeg, and other components.

## 10. Python and Nuitka

The native Darkelf Shadow CE 7.1.5 application is packaged using:

- Python 3.14.8
- Nuitka 4.1.3

Python is distributed under applicable Python Software Foundation licensing terms.

Nuitka and its applicable components retain their respective licensing terms.

These technologies relate to the application compilation and packaging workflow rather than the standalone QtWebEngine framework.

Project information:

- https://www.python.org/
- https://docs.python.org/3/license.html
- https://nuitka.net/
- https://github.com/Nuitka/Nuitka

## 11. Darkelf macOS WebAuthn / Touch ID Modifications

Darkelf-QtWebEngine includes custom modifications supporting native macOS WebAuthn, FIDO2, Touch ID, and local device-bound passkeys.

The official reference build uses the dedicated Keychain access group:

`C7352X2Z2S.com.darkelfbrowser.shadow.webauthn`

Darkelf-specific original portions of these modifications are distributed under LGPL-3.0, while modified and surrounding upstream source remains subject to applicable upstream licenses.

Apple, macOS, Touch ID, Keychain, Secure Enclave, and related Apple technologies remain subject to Apple's applicable terms and intellectual-property rights.

Darkelf Labs is not affiliated with or endorsed by Apple Inc.

## 12. Other Third-Party Components

Qt WebEngine and Chromium incorporate numerous additional third-party components under licenses including:

- BSD 2-Clause
- BSD 3-Clause
- MIT
- Apache-2.0
- ISC
- LGPL
- Unicode licenses
- Other applicable component-specific licenses

Each component retains its applicable copyright notices and licensing terms.

Builders and distributors must preserve the required notices and license texts associated with the actual source and binary components being distributed.

## 13. Software Bill of Materials

The reference engine has been verified to contain native Rust components.

However, compiled library counts and symbol inventories do not constitute a complete software bill of materials.

A complete release inventory should identify:

- Component names and versions.
- Upstream source revisions.
- Applicable SPDX license identifiers.
- Copyright notices.
- Required license texts.
- Source archive checksums.
- Darkelf-specific modifications.
- Applicable redistribution requirements.

The authoritative inventory must be generated from the actual corresponding source tree and release build configuration.

## 14. Corresponding Source and Relinking

See the following repository documentation:

- [QT_SOURCE.md](QT_SOURCE.md)
- [QT_RELINKING.md](QT_RELINKING.md)
- [BUILDING.md](BUILDING.md)
- [LICENSE.md](LICENSE.md)

Applicable corresponding source, modifications, build scripts, installation information, and license notices must be provided in accordance with the relevant open-source licenses.

## 15. Darkelf-QtWebEngine License

Darkelf-specific original source code, patches, scripts, build configuration, and tooling contained in this repository are distributed under:

**GNU Lesser General Public License version 3.0 (LGPL-3.0)**

unless otherwise indicated.

This license applies only to material for which Darkelf Labs or the applicable contributor holds copyright and has authority to license.

It does not relicense Qt, Chromium, FFmpeg, Skia, Rust libraries, Python, Nuitka, Apple software, or other third-party material.

All third-party components retain their respective upstream copyrights and licenses.

---

Copyright © 2026 Darkelf Labs and Darkelf-QtWebEngine contributors.

All third-party trademarks, copyrights, and intellectual-property rights remain the property of their respective owners.
