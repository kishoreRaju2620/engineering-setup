#!/usr/bin/env bash
# install-tools.sh
# Checks the OS, installs missing core developer tools where supported,
# creates a workspace directory, and verifies Git, Python, and Node.js versions.

set -euo pipefail

DEV_DIR="${DEV_DIR:-$HOME/dev}"
CHECK_ONLY=0
FAILURES=0

OS_FAMILY="unknown"
OS_DETAIL="unknown"
PKG_MANAGER="none"
APT_UPDATED=0

info() { printf '\n[INFO] %s\n' "$1"; }
ok()   { printf '[OK]   %s\n' "$1"; }
warn() { printf '[WARN] %s\n' "$1"; }
fail() { printf '[FAIL] %s\n' "$1" >&2; }

usage() {
  cat <<'EOF'
Usage: ./scripts/install-tools.sh [--check-only]

Options:
  --check-only   Check OS, dev directory, and installed versions without installing anything.
  -h, --help     Show this help message.

Environment variables:
  DEV_DIR        Development directory to create (default: $HOME/dev).
EOF
}

parse_args() {
  while [[ $# -gt 0 ]]; do
    case "$1" in
      --check-only) CHECK_ONLY=1 ;;
      -h|--help)
        usage
        exit 0
        ;;
      *)
        fail "Unknown option: $1"
        usage
        exit 1
        ;;
    esac
    shift
  done
}

detect_os() {
  local kernel
  kernel="$(uname -s)"

  case "$kernel" in
    Linux*)
      OS_FAMILY="linux"
      if [[ -r /etc/os-release ]]; then
        # shellcheck disable=SC1091
        source /etc/os-release
        OS_DETAIL="${PRETTY_NAME:-Linux}"
      else
        OS_DETAIL="Linux"
      fi

      if command -v apt-get >/dev/null 2>&1; then
        PKG_MANAGER="apt"
      elif command -v dnf >/dev/null 2>&1; then
        PKG_MANAGER="dnf"
      elif command -v pacman >/dev/null 2>&1; then
        PKG_MANAGER="pacman"
      fi
      ;;
    Darwin*)
      OS_FAMILY="macos"
      OS_DETAIL="macOS $(sw_vers -productVersion 2>/dev/null || echo '')"
      if command -v brew >/dev/null 2>&1; then
        PKG_MANAGER="brew"
      fi
      ;;
    MINGW*|MSYS*|CYGWIN*)
      OS_FAMILY="windows"
      OS_DETAIL="Windows (Git Bash / MSYS)"
      if command -v winget >/dev/null 2>&1; then
        PKG_MANAGER="winget"
      fi
      ;;
    *)
      OS_FAMILY="unknown"
      OS_DETAIL="$kernel"
      ;;
  esac

  ok "Detected OS: $OS_DETAIL (package manager: $PKG_MANAGER)"
}

# On Windows, Microsoft Store aliases can make `command -v python3` succeed even when
# Python is not actually installed. Confirming `--version` avoids false positives.
has_working_cmd() {
  local cmd="$1"
  command -v "$cmd" >/dev/null 2>&1 && "$cmd" --version >/dev/null 2>&1
}

find_python() {
  local candidate
  for candidate in python3 python; do
    if has_working_cmd "$candidate"; then
      echo "$candidate"
      return 0
    fi
  done
  return 1
}

install_package() {
  local label="$1"
  local linux_apt_pkg="$2"
  local dnf_pkg="$3"
  local pacman_pkg="$4"
  local brew_pkg="$5"
  local winget_id="$6"

  if [[ "$CHECK_ONLY" -eq 1 ]]; then
    warn "$label is missing (skipped install due to --check-only)"
    return 0
  fi

  info "Installing $label..."
  case "$PKG_MANAGER" in
    apt)
      if [[ "$APT_UPDATED" -eq 0 ]]; then
        sudo apt-get update -y
        APT_UPDATED=1
      fi
      sudo apt-get install -y "$linux_apt_pkg"
      ;;
    dnf)
      sudo dnf install -y "$dnf_pkg"
      ;;
    pacman)
      sudo pacman -Sy --noconfirm "$pacman_pkg"
      ;;
    brew)
      brew install "$brew_pkg"
      ;;
    winget)
      winget install --id "$winget_id" --exact --source winget --accept-package-agreements --accept-source-agreements
      ;;
    *)
      warn "No supported package manager found for $OS_DETAIL. Please install $label manually."
      return 1
      ;;
  esac
}

ensure_tool() {
  local cmd="$1"
  local label="$2"
  shift 2

  if [[ "$cmd" == "python3" ]]; then
    if find_python >/dev/null 2>&1; then
      ok "$label is already installed"
      return 0
    fi
  elif has_working_cmd "$cmd"; then
    ok "$label is already installed"
    return 0
  fi

  if ! install_package "$label" "$@"; then
    fail "Could not install $label automatically"
    FAILURES=$((FAILURES + 1))
  fi
}

create_dev_directory() {
  info "Setting up development directory"
  if [[ -d "$DEV_DIR" ]]; then
    ok "Development directory already exists: $DEV_DIR"
    return 0
  fi

  if [[ "$CHECK_ONLY" -eq 1 ]]; then
    warn "Development directory does not exist yet: $DEV_DIR (skipped due to --check-only)"
    return 0
  fi

  if mkdir -p "$DEV_DIR"; then
    ok "Created development directory: $DEV_DIR"
  else
    fail "Failed to create development directory: $DEV_DIR"
    FAILURES=$((FAILURES + 1))
  fi
}

verify_version() {
  local label="$1"
  local cmd="$2"
  local version_output=""

  if [[ "$cmd" == "python3" ]]; then
    local py_cmd
    if py_cmd="$(find_python)"; then
      version_output="$("$py_cmd" --version 2>&1 | head -n 1)"
      ok "$label: $version_output (via $py_cmd)"
      return 0
    fi
  elif has_working_cmd "$cmd"; then
    version_output="$("$cmd" --version 2>&1 | head -n 1)"
    ok "$label: $version_output"
    return 0
  fi

  fail "$label is not available or failed version check"
  FAILURES=$((FAILURES + 1))
}

main() {
  parse_args "$@"

  info "Starting environment setup"
  detect_os

  info "Checking required tools"
  ensure_tool "curl"    "curl"    "curl"   "curl"   "curl"   "curl" "cURL.cURL"
  ensure_tool "git"     "Git"     "git"    "git"    "git"    "git"  "Git.Git"
  ensure_tool "python3" "Python"  "python3" "python3" "python" "python" "Python.Python.3.13"
  ensure_tool "node"    "Node.js" "nodejs" "nodejs" "nodejs" "node" "OpenJS.NodeJS.LTS"

  create_dev_directory

  info "Verifying tool versions"
  verify_version "Git"     "git"
  verify_version "Python"  "python3"
  verify_version "Node.js" "node"

  echo
  if [[ "$FAILURES" -eq 0 ]]; then
    printf '[SUCCESS] Environment setup checks passed.\n'
    exit 0
  else
    printf '[FAILURE] Environment setup finished with %d error(s). Review the output above.\n' "$FAILURES" >&2
    exit 1
  fi
}

main "$@"
