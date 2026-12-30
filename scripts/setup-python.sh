#!/usr/bin/env bash
# setup-python.sh
# Verifies Python 3, pip, and venv availability, and optionally creates a
# local virtual environment in .venv.

set -euo pipefail

CREATE_VENV=0
VENV_DIR="${VENV_DIR:-.venv}"
FAILURES=0
PY_CMD=""

info() { printf '\n[INFO] %s\n' "$1"; }
ok()   { printf '[OK]   %s\n' "$1"; }
warn() { printf '[WARN] %s\n' "$1"; }
fail() { printf '[FAIL] %s\n' "$1" >&2; }

usage() {
  cat <<'EOF'
Usage: ./scripts/setup-python.sh [--create-venv]

Options:
  --create-venv  Create a Python virtual environment if it does not exist.
  -h, --help     Show this help message.

Environment variables:
  VENV_DIR       Target directory for the virtual environment (default: .venv).
EOF
}

parse_args() {
  while [[ $# -gt 0 ]]; do
    case "$1" in
      --create-venv) CREATE_VENV=1 ;;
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

find_python3() {
  local candidate version major
  for candidate in python3 python; do
    if command -v "$candidate" >/dev/null 2>&1 && "$candidate" --version >/dev/null 2>&1; then
      version="$("$candidate" --version 2>&1 | head -n 1)"
      major="$("$candidate" -c 'import sys; print(sys.version_info[0])' 2>/dev/null || echo '0')"
      if [[ "$major" -eq 3 ]]; then
        PY_CMD="$candidate"
        ok "Found $version (via $PY_CMD)"
        return 0
      fi
    fi
  done
  return 1
}

check_pip() {
  if "$PY_CMD" -m pip --version >/dev/null 2>&1; then
    ok "pip: $("$PY_CMD" -m pip --version | head -n 1)"
  else
    fail "pip is not available for $PY_CMD"
    warn "Debian/Ubuntu hint: sudo apt-get install -y python3-pip"
    FAILURES=$((FAILURES + 1))
  fi
}

check_venv() {
  if "$PY_CMD" -m venv --help >/dev/null 2>&1; then
    ok "venv module is available"
  else
    fail "venv module is not available for $PY_CMD"
    warn "Debian/Ubuntu hint: sudo apt-get install -y python3-venv"
    FAILURES=$((FAILURES + 1))
  fi
}

create_venv_if_requested() {
  if [[ "$CREATE_VENV" -eq 0 ]]; then
    return 0
  fi

  info "Setting up virtual environment at $VENV_DIR"
  if [[ -d "$VENV_DIR" ]]; then
    ok "Virtual environment already exists: $VENV_DIR"
    return 0
  fi

  if "$PY_CMD" -m venv "$VENV_DIR"; then
    ok "Created virtual environment: $VENV_DIR"
    printf '       Activate (Linux/macOS/WSL): source %s/bin/activate\n' "$VENV_DIR"
    printf '       Activate (Git Bash):        source %s/Scripts/activate\n' "$VENV_DIR"
  else
    fail "Failed to create virtual environment at $VENV_DIR"
    FAILURES=$((FAILURES + 1))
  fi
}

main() {
  parse_args "$@"

  info "Checking Python development environment"
  if ! find_python3; then
    fail "Python 3 is not installed. Run ./scripts/install-tools.sh first."
    exit 1
  fi

  check_pip
  check_venv
  create_venv_if_requested

  echo
  if [[ "$FAILURES" -eq 0 ]]; then
    printf '[SUCCESS] Python environment is ready.\n'
    exit 0
  else
    printf '[FAILURE] Python setup check found %d issue(s).\n' "$FAILURES" >&2
    exit 1
  fi
}

main "$@"
