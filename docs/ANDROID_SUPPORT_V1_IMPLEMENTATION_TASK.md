# Android Support v1 — Termux-native Implementation Task

## Goal

Make Free Claude Code usable directly on a non-rooted Android phone through a terminal environment, targeting Termux on ARM64 first. **A standalone APK is not required and is out of scope for this version.** The user wants to run FCC directly in Termux rather than install a separate Android app.

## Work location and safety

- Work only on the existing `android-support-v1` branch.
- Keep `main` and the existing desktop version unchanged.
- Do not create an APK, Android Studio project, or native Android wrapper for this scope.
- Audit the current codebase, packaging metadata, Python dependencies, native/system calls, startup scripts, and CI workflows before changing runtime behaviour.
- Do not assume Android compatibility. Verify dependency and runtime requirements for Termux on Android ARM64 wherever possible.
- Do not execute unreviewed third-party installer scripts as part of Android setup.
- Never expose API keys, tokens, or other secrets in logs, UI, test fixtures, or commits.

## Implementation tasks

1. Review `docs/ANDROID_SUPPORT_V1_PLAN.md` and `scripts/android/check-environment.sh`; continue the code and dependency compatibility audit.
2. Establish Termux on non-rooted Android ARM64 as the initial target. Document prerequisites and known limitations.
3. Prove whether the project's Python `>=3.14.10,<3.15` requirement can be satisfied in Termux. Verify the complete dependency graph, including packages with native components such as grpcio and tiktoken. Do not claim compatibility based on the preflight script alone.
4. If the supported interpreter range or dependencies are blocked, investigate a reproducible Termux-compatible build or a minimal, justified compatibility change. Do not loosen version pins without checking project compatibility and running tests.
5. After the runtime is proven, implement a safe, repeatable Termux-native installation path. Do not reuse the desktop installer unchanged and do not pipe unreviewed remote scripts directly into a shell.
6. Add Android-specific start, stop, status, update, and uninstall commands. Make operations idempotent, preserve user data where appropriate, and provide actionable errors.
7. Bind the service to localhost by default. Never silently expose a network port. Document Android process lifecycle, battery optimisation, and background-execution limitations.
8. Review the Admin UI at phone-browser sizes and make responsive changes only where needed, without breaking desktop layouts.
9. Handle Android storage permissions and app data safely. Keep credentials in Termux-private storage, not shared storage or source control.
10. Audit coding-agent integrations individually. Document which terminal-based agents are supported in Termux and which integrations remain desktop-only.
11. Add automated tests for platform detection, installer/lifecycle scripts, configuration, and security defaults. Add CI checks that can run without a physical Android device.
12. Update documentation with exact Termux install, first-run, start/stop, update, uninstall, and troubleshooting instructions. Do not publish guessed commands as verified instructions.
13. Run available tests, shell checks, lint/type checks, and builds. Record exact commands and results. Clearly distinguish CI checks from tests requiring a real Android device.
14. Open a **draft pull request** from `android-support-v1` to `main` only when implementation and available checks are complete. Do not merge it.

## Acceptance criteria

- The user can install and run FCC directly in Termux on a supported non-rooted Android ARM64 device, without an APK.
- The exact Python runtime and all required dependencies are verified, or any necessary compatibility changes are justified and tested.
- Android setup fails safely with actionable guidance on unsupported environments.
- Start, stop, status, update, and uninstall work repeatably and do not unexpectedly remove user data.
- Localhost-only networking is the default.
- No secrets are printed or committed.
- At least one end-to-end FCC coding workflow is verified on a real Android device before calling the Android version working.
- Documentation does not claim device validation unless it has actually happened.
- Existing desktop behaviour and `main` remain unchanged.

## Required workflow

Continue implementation rather than stopping at a plan. First verify the runtime and native dependency blockers, then build the smallest working Termux-native path. Keep changes small, run checks after each step, and report blockers with evidence. Do not create an APK.
