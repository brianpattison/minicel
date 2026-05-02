#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/lib.sh"
load_env_file

usage() {
  cat <<'EOF'
Usage: NETWORK_INTERFACE=<name> ./scripts/create-coolify-vm.sh [options]

Creates or starts a Multipass Ubuntu VM for Coolify. It does not install
Coolify or Docker.

Options:
  --name <name>       VM name. Default: coolify
  --image <image>     Ubuntu image. Default: 24.04
  --cpus <count>      CPU count. Default: 4
  --memory <size>     Memory size. Default: 6G
  --disk <size>       Disk size. Default: 80G
  --network <name>    Host network interface to bridge.
  -h, --help          Show this help.

Environment:
  NETWORK_INTERFACE   Required for initial VM creation.
  ASSUME_YES=1        Skip confirmation prompt.
EOF
}

VM_NAME="${VM_NAME:-coolify}"
UBUNTU_IMAGE="${UBUNTU_IMAGE:-24.04}"
VM_CPUS="${VM_CPUS:-4}"
VM_MEMORY="${VM_MEMORY:-6G}"
VM_DISK="${VM_DISK:-80G}"
VM_LAUNCH_TIMEOUT="${VM_LAUNCH_TIMEOUT:-1200}"
NETWORK_INTERFACE="${NETWORK_INTERFACE:-}"

while [[ $# -gt 0 ]]; do
  case "$1" in
    --name)
      VM_NAME="${2:-}"
      shift 2
      ;;
    --image)
      UBUNTU_IMAGE="${2:-}"
      shift 2
      ;;
    --cpus)
      VM_CPUS="${2:-}"
      shift 2
      ;;
    --memory)
      VM_MEMORY="${2:-}"
      shift 2
      ;;
    --disk)
      VM_DISK="${2:-}"
      shift 2
      ;;
    --network)
      NETWORK_INTERFACE="${2:-}"
      shift 2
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

require_multipass

if vm_exists "$VM_NAME"; then
  note "VM '$VM_NAME' already exists."
  state="$(vm_state "$VM_NAME")"
  if [[ "$state" != "Running" ]]; then
    note "Starting VM '$VM_NAME'..."
    multipass start "$VM_NAME"
  fi
  note ""
  "$SCRIPT_DIR/print-vm-ip.sh" "$VM_NAME"
  exit 0
fi

[[ -n "$NETWORK_INTERFACE" ]] || {
  note "NETWORK_INTERFACE is required for initial VM creation."
  note ""
  "$SCRIPT_DIR/list-network-interfaces.sh" || true
  die "set NETWORK_INTERFACE and run again"
}

if ! multipass networks --format csv | awk -F, 'NR > 1 {print $1}' | grep -Fxq "$NETWORK_INTERFACE"; then
  note "Network interface '$NETWORK_INTERFACE' was not found by Multipass."
  note ""
  "$SCRIPT_DIR/list-network-interfaces.sh" || true
  die "choose one of the interfaces above"
fi

interface_info="$(multipass networks --format csv | awk -F, -v iface="$NETWORK_INTERFACE" 'NR > 1 && $1 == iface {print tolower($0); exit}')"
if [[ "$interface_info" == *wifi* || "$interface_info" == *wi-fi* ]]; then
  warn "selected interface appears to be Wi-Fi; use Ethernet if the Mac mini can be wired."
fi

note "About to create Multipass VM:"
note "  name:    $VM_NAME"
note "  image:   $UBUNTU_IMAGE"
note "  cpus:    $VM_CPUS"
note "  memory:  $VM_MEMORY"
note "  disk:    $VM_DISK"
note "  network: $NETWORK_INTERFACE"
note ""
note "This creates a VM and bridged network device only. It does not install Coolify."
confirm_or_exit "Continue?"

multipass launch "$UBUNTU_IMAGE" \
  --name "$VM_NAME" \
  --cpus "$VM_CPUS" \
  --memory "$VM_MEMORY" \
  --disk "$VM_DISK" \
  --network "$NETWORK_INTERFACE" \
  --timeout "$VM_LAUNCH_TIMEOUT"

note ""
"$SCRIPT_DIR/print-vm-ip.sh" "$VM_NAME"
