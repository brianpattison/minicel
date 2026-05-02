#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/lib.sh"

usage() {
  cat <<'EOF'
Usage: ./scripts/check-multipass.sh [--install-with-homebrew]

Checks for Multipass. By default this script does not install anything.

Options:
  --install-with-homebrew  Run: brew install --cask multipass
  -h, --help              Show this help.
EOF
}

INSTALL_WITH_HOMEBREW=0

while [[ $# -gt 0 ]]; do
  case "$1" in
    --install-with-homebrew)
      INSTALL_WITH_HOMEBREW=1
      shift
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      die "unknown argument: $1"
      ;;
  esac
done

if command -v multipass >/dev/null 2>&1; then
  note "Multipass is installed."
  multipass version
  note ""
  note "Current Multipass driver:"
  multipass get local.driver 2>/dev/null || true
  exit 0
fi

note "Multipass is not installed."
note ""
note "Official macOS install path:"
note "  1. Download the latest macOS .pkg from:"
note "     https://canonical.com/multipass/install"
note "  2. Run the installer with an administrator account."
note "  3. Verify with: multipass version"
note ""
note "Optional Homebrew convenience path:"
note "  brew install --cask multipass"

if [[ "$INSTALL_WITH_HOMEBREW" == "1" ]]; then
  command -v brew >/dev/null 2>&1 || die "Homebrew is not installed."
  note ""
  note "About to install Multipass with Homebrew cask."
  confirm_or_exit "Continue?"
  brew install --cask multipass
fi
