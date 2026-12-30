<div align="center">

# Free Claude Code — Android / Termux

**Android-first development branch**

Run Free Claude Code directly on an Android phone or tablet through Termux. This project targets non-rooted ARM64 Android devices. Version 1 does not require a standalone APK.

[Android development branch](https://github.com/cooperyahooicloudhotmailgmail-crypto/free-claude-code/tree/android-support-v1) · [Build progress](https://github.com/cooperyahooicloudhotmailgmail-crypto/free-claude-code/actions) · [Android plan](docs/ANDROID_SUPPORT_V1_PLAN.md)

</div>

> [!WARNING]
> **Android support is not ready for normal installation yet.** The instructions below prepare and check your Android environment; they do not install a working FCC runtime. The project requires **Python `>=3.14.10,<3.15`**. The Termux ARM64 CI environment has now supplied Python **3.14.11**, but the complete dependency installation and native import checks have not yet run successfully. Do not try the desktop installer in Termux. Do not treat a successful environment check as proof that FCC works.

## 1. What this Android version is

- FCC runs on the phone inside the Termux terminal environment.
- The FCC Admin UI is intended to open in the phone's web browser.
- The first target is non-rooted Android on ARM64 (aarch64).
- The service must listen on the phone itself (localhost) by default.
- No APK, Android Studio project, or desktop computer is required for the intended v1 workflow.
- Some coding-agent integrations may remain desktop-only. Each one must be tested before it is described as supported.

## 2. Install Termux

1. Open the official Termux website: https://termux.dev/
2. Follow its current installation instructions and use an official distribution source linked there.
3. Do not install random repackaged Termux builds from third-party download sites.
4. Open Termux.
5. Allow the initial setup to finish.

Termux is the terminal environment. It is not FCC itself.

## 3. Update Termux packages

In the Termux terminal, enter:

```sh
pkg update
pkg upgrade
```

Read the package manager prompts before confirming. If an update reports an error, resolve that before continuing.

## 4. Install the diagnostic tools

Enter:

```sh
pkg install git curl wget openssh python clang make cmake pkg-config rust openssl libffi
```

These are preparation and diagnostic tools. Installing them does **not** install FCC or prove that FCC's dependencies can run on Android.

## 5. Check your phone

Enter these commands one at a time:

```sh
uname -m
python --version
clang --version
cmake --version
pkg-config --version
```

The initial target is ARM64. The architecture command should normally report `aarch64` or `arm64`.

**Important Python requirement:** the current project metadata requires `>=3.14.10,<3.15`. A different Python version is not currently confirmed as compatible. Do not try to bypass this requirement or force-install FCC if Termux provides a different version.

## 6. Download the Android development branch

Enter:

```sh
git clone --branch android-support-v1 --single-branch https://github.com/cooperyahooicloudhotmailgmail-crypto/free-claude-code.git
cd free-claude-code
```

This downloads the Android development branch into Termux's current directory.

If you already cloned the repository, enter its folder instead of cloning it again.

## 7. Run the read-only Android check

From inside the `free-claude-code` folder, enter:

```sh
sh scripts/android/check-environment.sh
```

The script checks basic environment details such as Termux, CPU architecture, available commands, Python version, and writable directories.

- `[OK]` means that individual check passed.
- `[WARN]` means the item needs attention or has not been confirmed.
- `[FAIL]` means a required preflight check failed.

This script is read-only. It does not install FCC, alter Android settings, or prove that native Python packages work.

## 8. Check development and test progress

You can view the live automated checks here:

https://github.com/cooperyahooicloudhotmailgmail-crypto/free-claude-code/actions

Open the latest **Android preflight checks** run and inspect each job. A shell-check success is not the same as a successful Android dependency installation.

### Latest verified CI result — 30 December 2026

The latest run is [Android preflight checks — run #13](https://github.com/cooperyahooicloudhotmailgmail-crypto/free-claude-code/actions/runs/52851509901), on commit `3b498234`.

- **Android preflight script:** passed. Shell syntax, whitespace, and the read-only safety checks passed.
- **Termux ARM64 environment:** Python 3.14.11 installed successfully and passed the project's Python version check.
- **FCC package installation:** not reached. The job stopped while copying the checked-out source because the Termux container did not have `/tmp` available (`cp: cannot create directory '/tmp/free-claude-code': No such file or directory`).
- **Native dependency imports:** not run. The CI failure is currently an environment setup issue, not evidence that the FCC dependencies are compatible or incompatible.
- **Real Android device:** not tested. The CI container is an ARM64-emulated Termux environment, not a physical phone.

The next CI fix is to create/use a writable temporary directory inside the Termux container before copying the source, then rerun the package installation and import probe.

The Android team is checking:

1. Whether Termux ARM64 can provide the exact required Python version.
2. Whether all required Python packages can be installed.
3. Whether native packages such as `grpcio` and `tiktoken` can import and run.
4. Whether the FCC server starts and the Admin UI opens locally.
5. Whether at least one coding-agent workflow works on a real Android device.

## 9. What is not available yet

Until the checks above pass, there is no verified Android command to install, start, stop, update, or uninstall FCC. Do not run the desktop install or uninstall scripts in Termux. The latest CI run has only confirmed the Python version and preflight checks; it has not installed FCC.

There is currently no verified Android release, no verified Termux installation command for FCC, and no claim that every supported desktop agent works on Android.

## 10. When Android support is ready

This README will be updated with tested, copy-and-paste instructions for:

1. Installing FCC and its verified dependencies in Termux.
2. First-time setup and provider configuration.
3. Starting FCC and opening the Admin UI in the phone browser.
4. Launching a supported coding agent.
5. Checking server status and stopping FCC.
6. Updating FCC without losing user settings.
7. Uninstalling FCC safely while choosing whether to keep user data.
8. Troubleshooting common Android and Termux problems.

These commands will only be published after they have been tested. Android background execution and battery restrictions will be documented, and FCC will remain localhost-only by default.

## Android development documents

- [Android support plan](docs/ANDROID_SUPPORT_V1_PLAN.md)
- [Termux implementation task](docs/ANDROID_SUPPORT_V1_IMPLEMENTATION_TASK.md)
- [Android preflight script](scripts/android/check-environment.sh)
- [Automated workflow](.github/workflows/android-preflight.yml)

## Project information

This is an independent open-source project and is not affiliated with or endorsed by Anthropic. Claude and Claude Code are trademarks of Anthropic.

- [Report a bug or request a feature](https://github.com/cooperyahooicloudhotmailgmail-crypto/free-claude-code/issues)
- [License](LICENSE) — GNU Affero General Public License v3 only (AGPL-3.0-only)
