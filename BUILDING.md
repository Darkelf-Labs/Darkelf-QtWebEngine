# Building Darkelf QtWebEngine 6.140.0 — macOS ARM64

Target: **Darkelf Shadow CE 7.1.5**

## Build Environment

| Component | Version |
|---|---|
| Qt SDK | 6.12.1 |
| QtWebEngine | 6.140.0 |
| Chromium | 140.0.7339.264 |
| Rust | 1.100.1 |
| Bindgen | 0.73.2 |
| Python | 3.14.8 |
| Clang | 21.0.0 |
| Architecture | Apple Silicon ARM64 |

## Requirements

- Apple Silicon Mac.
- Xcode and macOS SDK.
- Complete Qt 6.12.1 development SDK.
- Corresponding QtWebEngine 6.140.0 source.
- CMake, Ninja, Node.js, Rust, Bindgen and libClang.
- Python build dependencies.
- Darkelf source patches validated against QtWebEngine 6.140.0.

## 1. Prepare Dependencies

```bash
brew install cmake ninja node rust bindgen

python3 -m pip install html5lib spdx-tools
```

The installed toolchain versions should match the reference build environment where possible.

## 2. Configure Build Environment

```bash
export QT_PREFIX="/path/to/Qt/6.12.1/macos"
export SRC="/path/to/qtwebengine-everywhere-src-6.140.0"
export BUILD="$HOME/darkelf-qtwebengine-rust-build"
export STAGE="$HOME/darkelf-qtwebengine-rust-stage"

export LIBCLANG_PATH="$(xcode-select -p)/Toolchains/XcodeDefault.xctoolchain/usr/lib"

export RUST_SYSROOT="$(rustc --print sysroot)"
export RUSTC_REAL="$RUST_SYSROOT/bin/rustc"

export BINDGEN_REAL="$(python3 -c 'import os,shutil; print(os.path.realpath(shutil.which("bindgen")))')"

ulimit -n 65536
```

Verify the toolchain:

```bash
rustc --version
cargo --version
bindgen --version
clang --version
cmake --version
ninja --version
node --version
```

## 3. Apply Darkelf Patches

Validate all Darkelf-specific patches against the exact QtWebEngine 6.140.0 source before applying them.

The patch series must preserve the current WebAuthn configuration and dedicated Keychain access group:

`C7352X2Z2S.com.darkelfbrowser.shadow.webauthn`

Do not force incompatible patches or assume older QtWebEngine patches remain compatible.

## 4. Configure Rust-Enabled QtWebEngine

```bash
mkdir -p "$BUILD"
cd "$BUILD"

"$QT_PREFIX/bin/qt-configure-module" "$SRC" \
  -webengine-proprietary-codecs \
  -no-webengine-webrtc \
  -- \
  -DCMAKE_OSX_ARCHITECTURES=arm64 \
  -DCMAKE_BUILD_TYPE=Release \
  -DCMAKE_MAKE_PROGRAM="$(command -v ninja)" \
  -DFEATURE_webengine_rust_build=ON \
  -DQWERustc_EXECUTABLE="$RUSTC_REAL" \
  -DQWEBindgen_EXECUTABLE="$BINDGEN_REAL"
```

Verify the CMake configuration:

```bash
grep -E '^QT_FEATURE_(webengine_rust_build|qtwebengine_core_build|qtwebengine_build):' CMakeCache.txt
```

All three features should report `ON`.

## 5. Compile

```bash
caffeinate -i cmake --build "$BUILD" --parallel 2
```

Conservative parallelism is recommended for memory-constrained Apple Silicon systems. Chromium compilation requires substantial disk space, memory and time.

If compilation is interrupted, resume using the same build directory.

## 6. Verify Chromium Rust Configuration

Locate the generated GN executable and Chromium build directory:

```bash
GN="$BUILD/install/bin/gn"
OUT="$BUILD/src/core/Release/arm64"
CHROMIUM_SRC="$SRC/src/3rdparty/chromium"
```

Inspect effective build flags:

```bash
for flag in enable_rust enable_rust_cxx \
enable_rust_png pdf_enable_fontations \
v8_enable_temporal_support use_adler2; do
    echo "===== $flag ====="
    "$GN" args "$OUT" \
      --root="$CHROMIUM_SRC" \
      --list="$flag" --short
done
```

Reference configuration:

| Feature | Expected |
|---|---|
| enable_rust | true |
| enable_rust_cxx | true |
| enable_rust_png | true |
| pdf_enable_fontations | false |
| v8_enable_temporal_support | true |
| use_adler2 | true |
| enable_webrtc | false |
| proprietary_codecs | true |
| ffmpeg_branding | Chrome |
| target_cpu | arm64 |

## 7. Stage Frameworks

Install into a separate staging directory to avoid overwriting the original Qt SDK.

```bash
mkdir -p "$STAGE"

DESTDIR="$STAGE" cmake --install "$BUILD"
```

The staged Qt prefix is located at:

```bash
"$STAGE$QT_PREFIX"
```

Preserve framework symlinks, resources, helper applications and versioned directory structures.

## 8. Verify Native Rust Integration

```bash
ENGINE="$STAGE$QT_PREFIX/lib/QtWebEngineCore.framework/Versions/A/QtWebEngineCore"

file "$ENGINE"
otool -L "$ENGINE"

nm "$ENGINE" 2>/dev/null \
  > /tmp/darkelf-rust-symbols.txt
```

Inspect Rust component symbols:

```bash
for crate in skrifa read_fonts font_types \
serde_json_lenient skia_crust skia_cbridge \
temporal_capi temporal_rs icu_calendar \
icu_locale adler2 crc32fast hashbrown bytemuck; do
    printf "%-25s " "$crate"
    grep -ic "$crate" /tmp/darkelf-rust-symbols.txt
done
```

Count compiled Rust library artifacts:

```bash
find "$OUT" -type f -name '*.rlib' | wc -l
```

Darkelf Shadow CE 7.1.5 reference results:

- 182 Rust library artifacts.
- 12,886 Rust-related symbol matches.
- Native ARM64 Mach-O engine.
- Rust PNG and Temporal support enabled.

Symbol counts may vary between builds and are not a guarantee of binary equivalence or runtime security.

## 9. Package and Sign

Integrate the staged frameworks into the Darkelf Shadow CE application using the separate Nuitka release workflow.

The release workflow includes:

- Python 3.14.8 and Nuitka 4.1.3.
- Qt, PySide6 and Shiboken6 6.12.1.
- Custom Rust-enabled QtWebEngine framework replacement.
- Nested framework and helper signing.
- WebAuthn and Keychain entitlements.
- Developer ID signing and Hardened Runtime.
- Apple notarization and stapling.
- Signed DMG distribution.
- SHA-256 checksum generation.

This repository builds the custom browser engine, not the final application or DMG.

## 10. Runtime Verification

Test the packaged application for:

- Website loading and navigation.
- PNG image rendering.
- Font rendering.
- WebGL and hardware acceleration.
- Proprietary media playback.
- WebRTC disablement.
- Chromium renderer sandbox initialization.
- WebAuthn registration and authentication.
- Native macOS Touch ID.
- Canvas fingerprinting protection.
- Application signing and notarization.

## Licensing and Reproducibility

Preserve the exact upstream source archives, source hashes, Darkelf modifications, compiler versions, build configuration and applicable third-party licenses.

See `QT_SOURCE.md`, `QT_RELINKING.md`, `LICENSE.md` and `THIRD_PARTY_NOTICES.md`.

The reference engine has been successfully compiled and distributed. Independent reproduction using the repository's updated patch series remains subject to validation.

---

**Developed by Darkelf Labs.**

*Rust-enabled Chromium. Native Apple Silicon. Customized QtWebEngine.*
