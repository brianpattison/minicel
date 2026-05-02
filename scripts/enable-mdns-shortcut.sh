#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/lib.sh"
load_env_file

usage() {
  cat <<'EOF'
Usage: MDNS_INTERFACE=<vm-interface> ./scripts/enable-mdns-shortcut.sh [options]

Enables a Bonjour/mDNS shortcut for the Coolify dashboard, such as:

  http://minicel.local:8000

This is a convenience name for the dashboard only. It is not wildcard DNS for
apps and does not provide trusted HTTPS certificates.

Options:
  --name <name>       VM name. Default: coolify
  --hostname <name>   mDNS hostname. Default: minicel
  --interface <name>  VM network interface to advertise on.
  -h, --help          Show this help.

Environment:
  MDNS_INTERFACE      Required. Find candidates with: make vm-ip
  MDNS_HOSTNAME       Optional. Default: minicel
EOF
}

VM_NAME="${VM_NAME:-coolify}"
MDNS_HOSTNAME="${MDNS_HOSTNAME:-minicel}"
MDNS_INTERFACE="${MDNS_INTERFACE:-}"

while [[ $# -gt 0 ]]; do
  case "$1" in
    --name)
      VM_NAME="${2:-}"
      shift 2
      ;;
    --hostname)
      MDNS_HOSTNAME="${2:-}"
      shift 2
      ;;
    --interface)
      MDNS_INTERFACE="${2:-}"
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
vm_exists "$VM_NAME" || die "VM '$VM_NAME' does not exist."

state="$(vm_state "$VM_NAME")"
[[ "$state" == "Running" ]] || die "VM '$VM_NAME' is $state. Start it with: multipass start $VM_NAME"

[[ -n "$MDNS_INTERFACE" ]] || {
  note "MDNS_INTERFACE is required so the VM advertises the LAN-facing address."
  note ""
  "$SCRIPT_DIR/print-vm-ip.sh" "$VM_NAME" || true
  die "set MDNS_INTERFACE to the VM's bridged/LAN interface and run again"
}

[[ "$MDNS_HOSTNAME" =~ ^[a-zA-Z0-9]([a-zA-Z0-9-]{0,61}[a-zA-Z0-9])?$ ]] || {
  die "MDNS_HOSTNAME must be a valid single-label hostname"
}

note "About to enable mDNS dashboard shortcut:"
note "  VM:        $VM_NAME"
note "  hostname:  $MDNS_HOSTNAME.local"
note "  interface: $MDNS_INTERFACE"
note "  URL:       http://$MDNS_HOSTNAME.local:8000"
confirm_or_exit "Continue?"

multipass exec "$VM_NAME" -- bash -s -- "$MDNS_HOSTNAME" "$MDNS_INTERFACE" <<'REMOTE'
set -euo pipefail

mdns_hostname="$1"
mdns_interface="$2"

sudo hostnamectl set-hostname "$mdns_hostname"
sudo apt-get update
sudo DEBIAN_FRONTEND=noninteractive apt-get install -y avahi-daemon avahi-utils libnss-mdns

if grep -q '^#\?allow-interfaces=' /etc/avahi/avahi-daemon.conf; then
  sudo sed -i "s/^#\?allow-interfaces=.*/allow-interfaces=${mdns_interface}/" /etc/avahi/avahi-daemon.conf
else
  sudo sed -i "/^\[server\]/a allow-interfaces=${mdns_interface}" /etc/avahi/avahi-daemon.conf
fi

sudo tee /etc/avahi/services/minicel-coolify.service >/dev/null <<'EOF'
<?xml version="1.0" standalone="no"?>
<!DOCTYPE service-group SYSTEM "avahi-service.dtd">
<service-group>
  <name replace-wildcards="yes">Minicel Coolify on %h</name>
  <service>
    <type>_http._tcp</type>
    <port>8000</port>
    <txt-record>path=/</txt-record>
  </service>
</service-group>
EOF

sudo systemctl enable --now avahi-daemon
sudo systemctl restart avahi-daemon
REMOTE

note ""
note "mDNS shortcut enabled:"
note "  http://$MDNS_HOSTNAME.local:8000"
