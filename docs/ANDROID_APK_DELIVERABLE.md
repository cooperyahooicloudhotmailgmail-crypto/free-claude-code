# Android v1 — APK Deliverable (Required)

The Android v1 goal is an installable Android application package, not only a Termux setup guide.

## Required deliverable

Produce a working **debug APK** for Android ARM64 that can be installed on a compatible Samsung Galaxy phone and launched from the Android app drawer. Publish the APK as a downloadable GitHub Actions artifact (and attach it to a draft/pre-release only if the repository's release policy permits). Do not commit generated APK binaries to source control.

## Architecture decision — do this before implementation

Audit the existing Python application and select a supportable way to package and run its required functionality on Android. Evaluate options such as an embedded Python runtime (for example, Chaquopy where compatible) or a native Android client paired with a clearly documented local runtime. Prefer a self-contained APK if dependency compatibility allows it.

Do not label a Termux-only installation as an APK. If a separate Termux installation is unavoidable, state clearly that the APK is only a client and document the required companion setup; do not imply that installing the APK alone provides the complete product.

Record the selected architecture and evidence for dependency compatibility in the Android plan. Identify unsupported dependencies and replace or isolate them only where safe and practical.

## App requirements

- Native Android launcher entry and app identity.
- A usable mobile interface for the core Free Claude Code workflow.
- Clear first-run setup and actionable error messages.
- Secure handling of credentials using Android-appropriate protected storage; never put secrets in APK assets, logs, or source control.
- Localhost-only communication by default. Do not expose a service to the LAN without an explicit, informed user action.
- Start/stop/status behaviour that respects Android lifecycle and background-execution restrictions.
- Safe storage paths and Android permission handling.
- No root requirement.
- No silent installation of additional apps or execution of unreviewed remote scripts.

## Build and validation

- Add a reproducible Gradle build and GitHub Actions workflow to build the APK.
- Use a debug signing configuration suitable for testing; do not include private signing keys.
- Run unit tests, Android lint, and available build checks in CI.
- Validate APK structure, package ID, target/minimum SDK, ABI support, and that the APK installs on an emulator where available.
- Test launch and core workflow on a real Android device before claiming device compatibility. If no physical device is available, say so clearly and provide emulator/CI evidence only.
- Upload the resulting APK as a workflow artifact with a clear version/build label.
- Include installation, update, uninstall, permissions, and troubleshooting instructions.

## Acceptance criteria

Do not mark Android v1 complete until:
1. A real APK file has been built successfully.
2. The APK installs and launches on a supported Android environment.
3. The core advertised workflow works, or any companion runtime requirement is prominently disclosed.
4. Automated checks pass and their results are recorded.
5. No secrets or private signing material are included.

Keep all work on `android-support-v1`. Do not change or merge `main`. Do not claim the APK exists until the build has actually produced it.