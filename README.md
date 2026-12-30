<div align="center">

# Free Claude Code — Android / Termux

**Termux-native Android support (development status)**

Run Free Claude Code directly on a non-rooted Android ARM64 device through Termux. The v1 target is a Termux runtime; a standalone APK is not required.

[Main branch](https://github.com/cooperyahooicloudhotmailgmail-crypto/free-claude-code/tree/main) · [Build progress](https://github.com/cooperyahooicloudhotmailgmail-crypto/free-claude-code/actions) · [Android support plan](docs/ANDROID_SUPPORT_V1_PLAN.md)

</div>

> [!WARNING]
> **Android support is not yet verified as working.** The project requires Python `>=3.14.10,<3.15`. The Termux ARM64 CI probe must complete package installation and native imports before an install command can be considered supported. A passing environment check alone does not prove FCC works.

## Target and current limitations

- FCC is intended to run inside Termux on Android ARM64 (aarch64).
- The Admin UI is intended to be opened in the same phone's browser.
- No root access or standalone APK is required for this approach.
- Some integrated coding agents may remain desktop-only; each must be tested separately.
- The Android CI container is an emulated Termux environment, not a physical phone. Device, browser, background-process, and provider-flow testing remain separate release requirements.

## 1. Install Termux

Install Termux using an official distribution source linked from https://termux.dev/. Avoid repackaged builds from unrelated download sites.

## 2. Prepare Termux

Open Termux and run:

```sh
pkg update
pkg upgrade
pkg install git curl wget openssh python clang make cmake pkg-config rust openssl libffi
```

Read package-manager prompts before confirming. These packages prepare a development environment; they do not install FCC.

Check the device:

```sh
uname -m
python --version
```

The initial target is ARM64 and Python 3.14.10 or later within the 3.14 series. If Termux supplies a different Python version, stop rather than bypassing the project requirement.

## 3. Get the current main branch

```sh
git clone --branch main --single-branch https://github.com/cooperyahooicloudhotmailgmail-crypto/free-claude-code.git
cd free-claude-code
```

If the repository is already present, enter its directory and use `git switch main` followed by `git pull --ff-only`.

## 4. Run the read-only environment check

```sh
sh scripts/android/check-environment.sh
```

The check reports whether Termux, ARM64, required commands, Python, and writable directories are detected. It does not install packages, change Android settings, or test native Python dependencies.

- `[OK]` means that individual check passed.
- `[WARN]` means a requirement or capability is not confirmed.
- `[FAIL]` means a required preflight check failed.

## 5. Check automated results

Open the [GitHub Actions page](https://github.com/cooperyahooicloudhotmailgmail-crypto/free-claude-code/actions) and inspect the latest **Android preflight checks** and **CI** runs.

The Android workflow checks shell-script safety and attempts a package installation plus core native imports in an ARM64 Termux container. The general CI workflow runs project quality, pytest, and Playwright checks on pushes to main as well as pull requests.

A failed workflow can have different causes:
- **Startup failure:** GitHub did not successfully start the workflow runner; this is not a test result.
- **Preflight failure:** an environment or safety check failed.
- **Package-install failure:** a dependency could not be installed or built in the Termux environment.
- **Import failure:** an installed native package could not be imported.
- **Device validation pending:** the container passed, but a physical Android device has not yet been tested.

## 6. Installation status

There is not yet a verified FCC Termux install/start command. Do not run the desktop installer or assume that installing the preparation packages installs FCC. A Termux-specific installer and lifecycle commands will be added only after the dependency probe succeeds and their storage, security, and process behaviour have been tested.

## Release checklist

Android support will not be marked ready until the following have evidence:

1. Clean Termux ARM64 dependency installation.
2. Import checks for the required native dependencies.
3. Existing automated project tests and Android-specific checks.
4. FCC server starts and binds to localhost by default.
5. Admin UI opens locally in an Android browser.
6. Provider configuration and a basic request work.
7. At least one coding-agent workflow is verified on-device.
8. Start, stop, status, update, and uninstall behaviour is documented and tested.
9. Credentials and user data remain in Termux-private storage, with Android background restrictions documented.

See [docs/ANDROID_SUPPORT_V1_PLAN.md](docs/ANDROID_SUPPORT_V1_PLAN.md) for the development plan and evidence requirements.

## Project information

This is an independent open-source project and is not affiliated with or endorsed by Anthropic. Claude and Claude Code are trademarks of Anthropic.

- [Report a bug or request a feature](https://github.com/cooperyahooicloudhotmailgmail-crypto/free-claude-code/issues)
- [License](LICENSE) — GNU Affero General Public License v3 only (AGPL-3.0-only)
