#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/lib.sh"
load_env_file

usage() {
  cat <<'EOF'
Usage: ./scripts/install-macos-autostart.sh [options]

Installs a per-user macOS LaunchAgent that starts the Multipass Coolify VM when
you log in after a reboot.

Options:
  --name <name>       VM name. Default: coolify
  --uninstall         Bootout and remove the LaunchAgent and wrapper script.
  -h, --help          Show this help.

Environment:
  VM_NAME             VM name. Default: coolify
EOF
}

VM_NAME="${VM_NAME:-coolify}"
LABEL="com.brianpattison.minicel.coolify-vm"
STATE_DIR="$HOME/.minicel"
START_SCRIPT="$STATE_DIR/start-coolify-vm.sh"
PLIST="$HOME/Library/LaunchAgents/$LABEL.plist"
USER_ID="$(id -u)"
MULTIPASS_BIN="$(command -v multipass || true)"
UNINSTALL=0

while [[ $# -gt 0 ]]; do
  case "$1" in
    --name)
      VM_NAME="${2:-}"
      shift 2
      ;;
    --uninstall)
      UNINSTALL=1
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

[[ "$(uname -s)" == "Darwin" ]] || die "this autostart helper is for macOS only"

if [[ "$UNINSTALL" == "1" ]]; then
  note "About to uninstall macOS login autostart for VM '$VM_NAME'."
  note "This removes:"
  note "  $START_SCRIPT"
  note "  $PLIST"
  note "Logs at $STATE_DIR/autostart.log are kept."
  confirm_or_exit "Continue?"

  launchctl bootout "gui/$USER_ID/$LABEL" >/dev/null 2>&1 || true
  rm -f "$PLIST"
  rm -f "$START_SCRIPT"

  note ""
  note "Autostart uninstalled."
  exit 0
fi

[[ -n "$MULTIPASS_BIN" ]] || die "Multipass is not installed or not on PATH"

require_multipass
vm_exists "$VM_NAME" || die "VM '$VM_NAME' does not exist."

mkdir -p "$STATE_DIR" "$HOME/Library/LaunchAgents"

note "About to install macOS login autostart for VM '$VM_NAME'."
note "This creates:"
note "  $START_SCRIPT"
note "  $PLIST"
confirm_or_exit "Continue?"

cat >"$START_SCRIPT" <<EOF
#!/usr/bin/env bash
set -euo pipefail

LOG_FILE="\$HOME/.minicel/autostart.log"
MULTIPASS="$MULTIPASS_BIN"
VM_NAME="$VM_NAME"

mkdir -p "\$(dirname "\$LOG_FILE")"
exec >>"\$LOG_FILE" 2>&1

printf '\\n[%s] Starting Minicel autostart check\\n' "\$(date -u '+%Y-%m-%dT%H:%M:%SZ')"

for _ in {1..60}; do
  if "\$MULTIPASS" version >/dev/null 2>&1; then
    break
  fi
  sleep 5
done

if ! "\$MULTIPASS" version >/dev/null 2>&1; then
  printf '[%s] Multipass is not ready\\n' "\$(date -u '+%Y-%m-%dT%H:%M:%SZ')"
  exit 1
fi

"\$MULTIPASS" start "\$VM_NAME" || true
"\$MULTIPASS" list

printf '[%s] Minicel autostart check complete\\n' "\$(date -u '+%Y-%m-%dT%H:%M:%SZ')"
EOF

chmod 700 "$START_SCRIPT"

cat >"$PLIST" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN"
  "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>Label</key>
  <string>$LABEL</string>

  <key>ProgramArguments</key>
  <array>
    <string>$START_SCRIPT</string>
  </array>

  <key>RunAtLoad</key>
  <true/>

  <key>StandardOutPath</key>
  <string>$STATE_DIR/autostart.launchd.out.log</string>

  <key>StandardErrorPath</key>
  <string>$STATE_DIR/autostart.launchd.err.log</string>
</dict>
</plist>
EOF

plutil -lint "$PLIST" >/dev/null

launchctl bootout "gui/$USER_ID" "$PLIST" >/dev/null 2>&1 || true
launchctl bootstrap "gui/$USER_ID" "$PLIST"
launchctl enable "gui/$USER_ID/$LABEL"
launchctl kickstart -k "gui/$USER_ID/$LABEL"

note ""
note "Autostart installed and tested."
note "Check status with:"
note "  launchctl print gui/$USER_ID/$LABEL"
note "Check logs with:"
note "  tail -n 50 $STATE_DIR/autostart.log"
