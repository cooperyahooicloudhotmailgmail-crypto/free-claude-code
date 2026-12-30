#!/data/data/com.termux/files/usr/bin/sh
# Read-only Android/Termux compatibility preflight for Free Claude Code.
# This script does not install packages, change settings, or access user files.
set -eu

failures=0
warnings=0

pass() { printf '[OK]   %s\n' "$1"; }
warn() { warnings=$((warnings + 1)); printf '[WARN] %s\n' "$1"; }
fail() { failures=$((failures + 1)); printf '[FAIL] %s\n' "$1"; }

printf '%s\n' 'Free Claude Code — Android compatibility check' '============================================='

if [ "${TERMUX_VERSION:-}" != "" ] || [ "${PREFIX:-}" = "/data/data/com.termux/files/usr" ]; then
    pass "Termux environment detected"
else
    fail "Termux was not detected. Run this check inside the Termux app."
fi

case "$(uname -m 2>/dev/null || printf unknown)" in
    aarch64|arm64) pass "ARM64 CPU detected" ;;
    *) warn "CPU architecture is $(uname -m 2>/dev/null || printf unknown); ARM64 is the initial target" ;;
esac

if [ -r /system/build.prop ] || [ -d /system ]; then
    pass "Android system layout detected"
else
    warn "Android system files could not be confirmed"
fi

for command_name in sh curl git python python3 uv; do
    if command -v "$command_name" >/dev/null 2>&1; then
        pass "$command_name is available"
    else
        case "$command_name" in
            python|python3|uv) warn "$command_name is not installed; this check will not install it" ;;
            *) fail "$command_name is required for the planned setup workflow" ;;
        esac
    fi
done

if command -v python3 >/dev/null 2>&1; then
    python_version=$(python3 -c 'import sys; print(".".join(map(str, sys.version_info[:3])))' 2>/dev/null || true)
    if [ -n "$python_version" ]; then
        pass "Python version: $python_version"
        case "$python_version" in
            3.14.*)
                python_patch=${python_version#3.14.}
                case "$python_patch" in
                    ''|*[!0-9]*) warn "Could not parse the Python 3.14 patch version" ;;
                    *)
                        if [ "$python_patch" -ge 10 ]; then
                            pass "Python $python_version satisfies the project's >=3.14.10,<3.15 requirement"
                        else
                            warn "Project requires Python >=3.14.10,<3.15; found $python_version"
                        fi
                        ;;
                esac
                ;;
            *) warn "Project requires Python >=3.14.10,<3.15; found $python_version" ;;
        esac
    else
        warn "Python is present but its version could not be read"
    fi
fi

if command -v uv >/dev/null 2>&1; then
    uv_version=$(uv --version 2>/dev/null || true)
    [ -z "$uv_version" ] || pass "$uv_version"
fi

if [ -d "$HOME" ] && [ -w "$HOME" ]; then
    pass "Termux home directory is writable"
else
    fail "Home directory is not writable"
fi

termux_tmp="${PREFIX:-/nonexistent}/tmp"
if [ -d "$termux_tmp" ] && [ -w "$termux_tmp" ]; then
    pass "Termux temporary directory is writable"
else
    warn "Termux temporary directory is not writable or PREFIX is unavailable"
fi

printf '\n%s\n' 'Important: this is a preflight only. It does not prove that all native' \
    'Python dependencies, coding agents, background services, or provider flows' \
    'work on Android. No packages or settings were changed.'

printf '\nResults: %s failure(s), %s warning(s).\n' "$failures" "$warnings"
[ "$failures" -eq 0 ]
