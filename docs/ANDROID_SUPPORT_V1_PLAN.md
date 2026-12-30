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
