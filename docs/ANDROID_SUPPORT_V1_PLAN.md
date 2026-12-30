# Android Support — Version 1 Development Plan

This branch, `android-support-v1`, is the isolated development line for Android support. The existing `main` branch is intentionally unchanged and remains the stable version.

## Objective

Make Free Claude Code usable directly on a non-rooted Android phone or tablet, prioritising ARM64 devices.

## Phase 1 — Compatibility audit

Before changing runtime behaviour, audit:

- Python and `uv` support on Android/Termux ARM64.
- Native dependencies and packages that require Linux-specific APIs or compiled wheels.
- Existing server, Admin UI, launchers, filesystem access, and provider integrations.
- Android process lifecycle, battery optimisation, and background execution constraints.
- Which coding-agent clients can actually run in Termux and which are desktop-only.

Record findings and do not advertise unsupported features as working.

## Phase 2 — Android runtime

Preferred first implementation: a documented Termux-based installation, if the dependency audit confirms it is viable. Avoid root requirements.

Provide Android-specific commands or scripts for setup, start, stop, status, update, and uninstall. Keep the existing desktop installation paths unchanged.

## Phase 3 — Mobile experience and security

- Make the Admin UI practical on a phone-sized browser.
- Restrict project access to user-selected directories and follow Android storage permissions.
- Keep provider credentials and authentication tokens protected.
- Bind services to localhost by default; remote access must require explicit authenticated configuration.
- Explain Android background-process and battery restrictions honestly.

## Phase 4 — Verification

Add automated tests for supported logic and document physical-device/emulator checks:

1. Clean install on ARM64 Android/Termux without root.
2. Server startup and shutdown.
3. Admin UI access from the same device.
4. Provider configuration and a basic model request.
5. At least one coding-agent workflow, if compatible.
6. Storage permission boundaries and authentication.
7. Update and uninstall behaviour.

## Acceptance criteria

Android support is only considered released when a non-rooted ARM64 Android device can complete the supported install, launch FCC, open the Admin UI, configure a provider, and run at least one verified coding workflow.

## Release and compatibility policy

- `main` remains the existing stable desktop version.
- Android work stays on `android-support-v1` until reviewed and tested.
- Do not merge this branch into `main` or replace the stable version until the user explicitly approves the release.
- Keep Android-specific limitations and supported device/runtime versions documented.

## Compatibility audit — expanded findings

### Findings from source inspection

- The project requires **exactly Python 3.14.10** (`requires-python = "==3.14.10"`), rather than a flexible Python 3.14 range. The repository's current installer is built around desktop environments and the `uv` toolchain; it is not a safe Android installer.
- The core runtime is a Python/FastAPI server exposed as `fcc-server`. This is a possible service boundary, but no Android lifecycle wrapper or mobile-native entry point currently exists.
- The dependency set includes packages with native or platform-sensitive components, notably `tiktoken`, `grpcio`, `grpcio-tools`, `cryptography` (including transitive use), and image/desktop integrations. Several desktop-only dependencies are platform-marked, but the remaining dependency set still needs an Android ARM64 build/install matrix.
- The package metadata also requires a recent `uv` version. The presence of Termux packages such as Clang, Rust, CMake, OpenSSL, and libffi does not prove that pinned Python packages can compile or run under Android's Bionic libc.
- The current Admin UI and API can potentially be exposed through a localhost-only mobile client, but a repository-wide UI/API and authentication review is still required before implementing that client.
- No Android Gradle project, Android manifest, APK build workflow, or verified APK artifact was present in the inspected Android deliverables. No physical Android device or emulator is connected to this development session, so install/launch and provider-workflow validation cannot be performed here.

### Architecture decision

Do **not** claim that the existing Python package can be embedded in a self-contained APK yet. The lowest-risk first architecture to investigate is:

1. Keep the existing Python/FastAPI engine as a separate runtime, initially evaluated under Termux ARM64.
2. Build a native Android APK as a mobile control client only if the server's authenticated localhost API can support the required workflow safely.
3. Keep the service bound to loopback by default. The APK must not silently expose the service to a LAN.
4. Treat a companion Termux runtime as a clearly disclosed requirement unless and until an embedded runtime is proven to support every required dependency.
5. Do not produce a placeholder APK and describe it as a working FCC app. The APK deliverable must connect to a working engine and pass an end-to-end workflow.

This is a provisional architecture, not a completed compatibility proof. It deliberately avoids promising that installing the APK alone will install or run the complete product.

### Blockers and evidence

- **Python runtime:** exact 3.14.10 availability in Termux and Android compatibility have not been verified.
- **Native dependencies:** Android ARM64 wheels or reproducible source builds have not been verified for the complete dependency graph.
- **Agent compatibility:** the installer integrates many external coding agents; their Android/Termux support must be checked individually. Do not assume desktop agents run on Android.
- **APK packaging:** no Android project or build pipeline currently exists on this branch.
- **Device validation:** no emulator or physical Android device is available in this session.

### Implementation sequence

1. Add an Android-specific dependency audit and CI checks that can run on Linux without modifying desktop behaviour.
2. Test the exact Python version and native dependency installation path on an Android ARM64/Termux environment; stop safely if the pinned runtime cannot be obtained.
3. Audit the server's bind address, authentication, configuration storage, and Admin UI mobile responsiveness.
4. Implement lifecycle and storage handling only after the runtime is proven; otherwise implement and document a companion-runtime client architecture.
5. Add a real Gradle APK workflow, structural checks, and an artifact upload. Do not label a client-only APK as a standalone FCC installation.
6. Complete emulator/device installation, launch, provider configuration, and at least one coding workflow before marking Android v1 complete.

## Initial audit findings

The first repository review found:

- The current package metadata pins exactly Python 3.14.10. Android availability of that exact interpreter build and all required wheels must be verified before using the existing installer.
- The dependency set includes compiled/native packages (including grpcio, tiktoken, cryptography transitively, and other networking/provider libraries). A successful Python install alone will not establish runtime compatibility.
- The desktop installer is a broad multi-agent installer and downloads several third-party installers. It should not be reused unchanged as an Android installer.
- The core server entry point is a Python console script, which gives us a possible Termux-first path if dependency and process-lifecycle checks pass.

A read-only preflight script has been added at `scripts/android/check-environment.sh`. It checks for Termux, architecture, basic tools, Python/uv presence, and writable Termux directories. It deliberately does not install packages or modify device settings. Passing this preflight is not an Android compatibility certification.

## Immediate next checks

1. Validate the preflight script with a POSIX shell syntax check.
2. Inspect runtime imports and platform-specific code for unsupported native dependencies.
3. Build a minimal dependency install/test matrix for Termux ARM64 before adding an installer.
4. Test on a real non-rooted Android device or a representative Termux environment. Do not claim a working Android release based only on desktop CI.


## Scope update — Termux-native Android runtime (supersedes APK work)

The user has clarified that a standalone APK is **not required**. The target is to run FCC directly on Android through a terminal environment, with Termux ARM64 as the initial target. Do not spend effort building a native APK or Android UI wrapper for v1. Keep the existing desktop version and `main` branch unchanged.

### Revised architecture

- Use Termux as the Android runtime and shell environment.
- First prove whether the exact Python 3.14.10 requirement and the complete dependency graph can be installed and run on supported Termux ARM64 devices.
- If the exact Python requirement or a required native dependency is unavailable, investigate a reproducible, supported Termux-compatible build or a carefully reviewed compatibility change. Do not silently loosen the Python pin or patch dependency constraints without tests.
- Once the runtime is proven, provide a Termux-specific installer and lifecycle commands (start, stop, status, update, uninstall). Do not reuse the desktop installer unchanged.
- Keep FCC bound to loopback by default, protect credentials in Termux-private storage, and document Android background/battery restrictions.
- Make the existing Admin UI usable in the phone browser where feasible; no separate APK is in scope.
- Clearly distinguish supported terminal workflows from desktop-only integrations. Do not imply every integrated coding agent works on Android.

### Revised verification gates

1. Confirm Termux ARM64 and the exact Python runtime.
2. Install and import every required dependency from a clean Termux environment.
3. Run existing automated tests and Android-specific shell checks.
4. Start FCC, access the Admin UI locally in an Android browser, configure a provider, and complete a basic request.
5. Verify at least one supported coding-agent workflow on-device.
6. Verify localhost-only defaults, credential handling, storage boundaries, and lifecycle scripts.
7. Record device model, Android version, Termux source/version, commands, and results. If no real device is available, mark device verification as pending.

**Release status:** Android/Termux remains in development until these gates pass. The preflight script is diagnostic only and is not an installer or compatibility certification.


## Python / Termux compatibility investigation — 2026-12-30

### Confirmed metadata mismatch

- Both `pyproject.toml` and `uv.lock` currently require exactly Python `3.14.10`.
- The current Termux package repository exposes Python `3.14.11` for AArch64. Therefore a normal Termux `pkg install python` does not provide the exact pinned patch release.
- Python.org publishes Android AArch64 embeddable builds for Python 3.14.10 and 3.14.11, but that is a separate Android distribution and is not proof that the official Termux runtime, package manager, or native dependency stack is compatible.
- Do not silently change the global Python pin yet. First establish whether FCC and its full dependency graph pass on Termux's current Python 3.14.11; if so, change the project constraint and regenerate the lockfile only after the normal project test suite passes.

### Native dependency wheel audit

Inspection of the checked-in `uv.lock` found an Android ARM64 wheel for `aiohttp`, but no Android ARM64 wheel entries for several important native/platform-sensitive packages, including:

- `grpcio` and `grpcio-tools`
- `tiktoken`
- `pydantic-core`
- `cryptography`
- `frozenlist`, `multidict`, `propcache`, and `yarl`

This does not prove these packages cannot be built for Termux. It means the lockfile does not currently provide prebuilt Android ARM64 wheels for them, so source builds or a verified alternative distribution may be required. Their build and runtime behaviour must be tested in a Bionic/Termux environment.

### CI improvements

The Android workflow now:
- runs when `pyproject.toml`, `uv.lock`, source files, Android scripts, or Android docs change;
- retains the safe shell preflight check;
- adds an ARM64-emulated `termux/termux-docker:aarch64` job that installs Termux Python and attempts the FCC package install plus core native imports.

The container job is a Termux/Bionic compatibility probe, not a full physical-device test. It cannot validate Android background execution, Android app permissions, or every device-specific integration. See the workflow run linked from the repository Actions page for its current result.

### Current status

- Python compatibility: **blocked pending the Termux ARM64 CI result**. The exact `3.14.10` pin does not match the currently published Termux `3.14.11` package.
- Native dependency compatibility: **unverified**; several locked native dependencies have no Android ARM64 wheel in the lockfile.
- No installer or lifecycle scripts should be added until the runtime and dependency installation path are proven.
