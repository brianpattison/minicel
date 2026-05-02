#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/lib.sh"

require_multipass

note "Interfaces Multipass can connect VM network devices to:"
note ""
multipass networks
note ""
note "Choose the Ethernet interface when available. Bridged networking over Wi-Fi can be less reliable."
note "Use the selected name as NETWORK_INTERFACE, for example:"
note "  NETWORK_INTERFACE=en0 make create-vm"
