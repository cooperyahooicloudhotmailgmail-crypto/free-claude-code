# Android / Termux Support Plan

## Scope

The Android v1 target is **Free Claude Code running directly inside Termux** on a non-rooted ARM64 Android device. A standalone APK, Android Studio project, or native Android wrapper is not part of this v1 scope.

Development and verification changes are being made on `main` as requested. The existing desktop workflows and supported desktop platforms must remain intact.

## Current status

Android/Termux support remains **experimental and unverified**. Do not advertise a working Android install until the release gates below pass.

Known facts:
- Project metadata requires Python `>=3.14.10,<3.15`.
- Termux ARM64 has previously supplied Python 3.14.11 in the emulated CI container.
- Several locked dependencies have no Android ARM64 wheel entries, including grpcio, grpcio-tools, tiktoken, pydantic-core, cryptography, frozenlist, multidict, propcache, and yarl. They may build from source, but that has not been established.
- The existing preflight script is diagnostic only. It does not install FCC or verify native dependencies.
- No physical Android device has been validated in this development session.

## Architecture

1. Use Termux as the Python and shell runtime.
2. Keep the service bound to loopback by default; do not expose it to a LAN unless the user explicitly configures authenticated remote access.
3. Keep credentials and FCC data in Termux-private storage. Do not request broad Android storage access without a demonstrated need.
4. Use a Termux-specific install and lifecycle flow. Do not reuse the desktop installer unchanged.
5. Open the existing Admin UI in the phone browser where its layout and API behaviour support it.
6. Describe coding-agent integrations individually. Do not assume desktop agents work in Termux.

## CI and test strategy

The Android preflight workflow runs on changes to Android-relevant source, metadata, scripts, and documentation, and can also be run manually. It performs:

- POSIX shell syntax and read-only safety checks.
- An ARM64-emulated Termux container probe.
- Python version verification.
- FCC package installation attempt.
- Core native dependency import checks.

This container is useful compatibility evidence but is not equivalent to a physical Android device. The general CI workflow also runs on pushes to `main`, manual dispatch, and pull requests; it covers the existing quality, pytest, and Playwright suites.

A GitHub Actions **startup failure** means the runner did not start the workflow. It is distinct from a job that started and failed a command. Review job logs before attributing a failure to project code.

## Release gates

Do not mark Android support as ready until all applicable gates have evidence:

1. A clean Termux ARM64 environment can install the complete required dependency set.
2. Required native modules install and import successfully.
3. Existing project quality checks and tests pass.
4. FCC starts reliably and listens on localhost by default.
5. The Admin UI loads in an Android browser on the same device.
6. A provider can be configured and a basic request succeeds.
7. At least one supported coding-agent workflow completes on-device.
8. Start, stop, status, update, and uninstall commands are tested.
9. Credentials and user data remain in Termux-private storage.
10. Android background execution and battery restrictions are documented.

If no physical device is available, device-specific gates must remain explicitly pending.

## Dependency compatibility investigation

The absence of Android ARM64 wheels for several packages is a build risk, not proof of incompatibility. The CI probe should retain clear failure output for the package that cannot install or import. If a dependency fails, investigate a reproducible Termux-supported build or an upstream-supported alternative. Do not silently loosen dependency constraints or claim compatibility based on a partial install.

## Safe preflight script

`scripts/android/check-environment.sh` is intentionally read-only. It checks Termux detection, architecture, basic commands, Python version, and writable Termux directories. It must not install packages, change settings, delete files, or access unrelated user data.

## Documentation policy

README instructions must refer to the current `main` branch and must not contain stale workflow results presented as current status. Update status only from actual GitHub Actions results. Never publish an FCC installation command until the installation path has been tested.
