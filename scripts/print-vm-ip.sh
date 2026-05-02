#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/lib.sh"
load_env_file

VM_NAME="${1:-${VM_NAME:-coolify}}"

require_multipass
vm_exists "$VM_NAME" || die "VM '$VM_NAME' does not exist."

state="$(vm_state "$VM_NAME")"
[[ "$state" == "Running" ]] || die "VM '$VM_NAME' is $state. Start it with: multipass start $VM_NAME"

note "Addresses from Multipass:"
multipass list --format csv | awk -F, -v vm="$VM_NAME" 'NR == 1 || $1 == vm {print}'
note ""
note "IPv4 addresses from inside the VM:"
if ! multipass exec "$VM_NAME" -- sh -lc "ip -4 -br address show scope global | awk '{print \$1 \" \" \$3}'"; then
  warn "could not query inside the VM yet; cloud-init or Multipass SSH may still be settling."
  warn "retry with: make vm-ip"
fi
note ""
note "Use the LAN/bridged address for Coolify and DNS records."
note "Dashboard after install: http://<coolify-vm-lan-ip>:8000"
