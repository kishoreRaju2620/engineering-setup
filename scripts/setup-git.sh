#!/usr/bin/env bash
# setup-git.sh
# Configures global Git username, email, and sensible defaults without
# silently overwriting existing settings (unless --force is passed).

set -euo pipefail

FORCE=0

info() { printf '\n[INFO] %s\n' "$1"; }
ok()   { printf '[OK]   %s\n' "$1"; }
warn() { printf '[WARN] %s\n' "$1"; }
fail() { printf '[FAIL] %s\n' "$1" >&2; }

usage() {
  cat <<'EOF'
Usage: ./scripts/setup-git.sh [--force]

Options:
  --force     Prompt for and overwrite existing Git user.name / user.email.
  -h, --help  Show this help message.

Environment variables (optional, skips interactive prompts):
  GIT_USER_NAME
  GIT_USER_EMAIL
EOF
}

parse_args() {
  while [[ $# -gt 0 ]]; do
    case "$1" in
      --force) FORCE=1 ;;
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

prompt_non_empty() {
  local label="$1"
  local value=""

  while [[ -z "$value" ]]; do
    read -r -p "Enter Git $label: " value
    # Trim leading and trailing whitespace
    value="$(printf '%s' "$value" | sed -e 's/^[[:space:]]*//' -e 's/[[:space:]]*$//')"
    if [[ -z "$value" ]]; then
      warn "$label cannot be empty."
    fi
  done

  printf '%s' "$value"
}

configure_identity() {
  local current_name current_email new_name new_email

  current_name="$(git config --global --get user.name || true)"
  current_email="$(git config --global --get user.email || true)"

  if [[ -n "$current_name" && "$FORCE" -eq 0 && -z "${GIT_USER_NAME:-}" ]]; then
    ok "Git user.name already set: $current_name"
  else
    if [[ -n "${GIT_USER_NAME:-}" ]]; then
      new_name="$GIT_USER_NAME"
    else
      new_name="$(prompt_non_empty "user.name")"
    fi
    git config --global user.name "$new_name"
    ok "Set Git user.name to: $new_name"
  fi

  if [[ -n "$current_email" && "$FORCE" -eq 0 && -z "${GIT_USER_EMAIL:-}" ]]; then
    ok "Git user.email already set: $current_email"
  else
    if [[ -n "${GIT_USER_EMAIL:-}" ]]; then
      new_email="$GIT_USER_EMAIL"
    else
      new_email="$(prompt_non_empty "user.email")"
    fi

    if [[ "$new_email" != *"@"* ]]; then
      fail "Invalid email address: $new_email"
      exit 1
    fi

    git config --global user.email "$new_email"
    ok "Set Git user.email to: $new_email"
  fi
}

configure_defaults() {
  info "Applying sensible Git defaults"
  git config --global init.defaultBranch main
  git config --global pull.rebase false

  case "$(uname -s)" in
    MINGW*|MSYS*|CYGWIN*)
      git config --global core.autocrlf true
      ok "Set core.autocrlf=true (Windows)"
      ;;
    *)
      git config --global core.autocrlf input
      ok "Set core.autocrlf=input (Unix)"
      ;;
  esac

  ok "Set init.defaultBranch=main and pull.rebase=false"
}

main() {
  parse_args "$@"

  info "Configuring Git"
  if ! command -v git >/dev/null 2>&1; then
    fail "Git is not installed. Run ./scripts/install-tools.sh first."
    exit 1
  fi

  configure_identity
  configure_defaults

  printf '\nCurrent Git identity:\n'
  printf '  user.name  = %s\n' "$(git config --global --get user.name)"
  printf '  user.email = %s\n' "$(git config --global --get user.email)"
  printf '\n[SUCCESS] Git configuration complete.\n'
}

main "$@"
