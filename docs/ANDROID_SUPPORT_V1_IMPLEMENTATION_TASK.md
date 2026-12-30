# Android Support v1 — Implementation Task

## Goal

Implement a usable Android/Termux version of Free Claude Code as a separate v1, while keeping the existing desktop version and `main` branch unchanged.

## Work location and safety

- Work only on the existing `android-support-v1` branch.
- Do not merge into `main` or replace the existing release.
- Begin by auditing the current codebase, packaging metadata, Python dependencies, native/system calls, startup scripts, and CI workflows.
- Do not assume Android compatibility. Verify dependency and runtime requirements for Termux on Android ARM64 wherever possible.
- Do not execute unreviewed third-party installer scripts as part of Android setup.
- Never expose API keys, tokens, or other secrets in logs, UI, test fixtures, or commits.

## Implementation tasks

1. Review `docs/ANDROID_SUPPORT_V1_PLAN.md` and `scripts/android/check-environment.sh`; complete the code and dependency compatibility audit.
2. Establish the initial supported target: Termux on Android ARM64. Document prerequisites and known limitations.
3. Implement a safe, repeatable Termux-native installation path. Avoid desktop-only package managers and unsupported system assumptions. Pin compatible dependency versions only after verifying availability.
4. Add Android-specific start, stop, status, update, and uninstall commands. Make operations idempotent and provide clear errors.
5. Bind the service to localhost by default. Never silently expose a network port. Document Android process and background-execution limitations honestly.
6. Add a mobile-friendly Admin UI or responsive adjustments to the existing UI without breaking desktop layouts.
7. Handle Android storage permissions and app data safely. Keep credentials out of shared storage and source control.
8. Add automated tests for platform detection, install scripts, lifecycle commands, configuration, and security defaults. Add CI checks that can run without a physical Android device.
9. Update documentation with exact install, use, update, and uninstall instructions; troubleshooting; supported Android/Termux versions; and limitations.
10. Run all available tests, shell checks, lint/type checks, and builds. Record exact commands and results. Distinguish automated checks from tests requiring a real device.

## Acceptance criteria

- Existing desktop behaviour and `main` remain unchanged.
- Android setup fails safely with actionable guidance on unsupported environments.
- Android install and lifecycle commands are repeatable and do not damage user data.
- Localhost-only networking is the default.
- No secrets are printed or committed.
- CI passes for all checks that can be run in CI.
- Documentation does not claim device validation unless it has actually happened.
- Open a **draft pull request** from `android-support-v1` to `main` only when implementation and available checks are complete. Do not merge it.

## Required workflow

First add a concise audit summary to `docs/ANDROID_SUPPORT_V1_PLAN.md`, covering compatibility findings, blockers, and the proposed implementation approach. Then proceed with implementation rather than stopping at a plan. Keep changes small, test each step, and report any blocker with evidence.
