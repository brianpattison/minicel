#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/lib.sh"
load_env_file

usage() {
  cat <<'EOF'
Usage: ./scripts/coolify-install-command.sh [--run]

Prints the Coolify install command for the Multipass VM. By default this does
not install anything.

Options:
  --run       Run the installer inside the VM after confirmation.
  -h, --help  Show this help.
EOF
}

RUN_INSTALLER=0
VM_NAME="${VM_NAME:-coolify}"
INSTALL_CMD='curl -fsSL https://cdn.coollabs.io/coolify/install.sh | sudo bash'

while [[ $# -gt 0 ]]; do
  case "$1" in
    --run)
      RUN_INSTALLER=1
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

cat <<EOF
Coolify official quick installer for Ubuntu LTS:

  $INSTALL_CMD

Run it manually in the VM:

  multipass shell $VM_NAME
  $INSTALL_CMD

Or run it from macOS through Multipass:

  multipass exec $VM_NAME -- bash -lc '$INSTALL_CMD'

The installer will install Docker Engine, configure /data/coolify, create SSH
keys used by Coolify, and start the Coolify containers.
EOF

if [[ "$RUN_INSTALLER" == "1" ]]; then
  require_multipass
  vm_exists "$VM_NAME" || die "VM '$VM_NAME' does not exist."
  state="$(vm_state "$VM_NAME")"
  [[ "$state" == "Running" ]] || die "VM '$VM_NAME' is $state. Start it with: multipass start $VM_NAME"
  note ""
  note "About to run the Coolify installer inside VM '$VM_NAME'."
  note "This installs Docker Engine and Coolify inside that Ubuntu VM."
  confirm_or_exit "Continue?"
  multipass exec "$VM_NAME" -- bash -lc "$INSTALL_CMD"
fi
