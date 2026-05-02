#!/usr/bin/env bash

repo_root() {
  cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd
}

die() {
  printf 'error: %s\n' "$*" >&2
  exit 1
}

note() {
  printf '%s\n' "$*"
}

warn() {
  printf 'warning: %s\n' "$*" >&2
}

load_env_file() {
  local env_file="${1:-$(repo_root)/.env}"
  [[ -f "$env_file" ]] || return 0

  while IFS='=' read -r key value; do
    [[ "$key" =~ ^[A-Za-z_][A-Za-z0-9_]*$ ]] || continue
    [[ -n "${!key+x}" ]] && continue
    value="${value%$'\r'}"
    export "$key=$value"
  done < <(sed -e 's/[[:space:]]*#.*$//' -e '/^[[:space:]]*$/d' "$env_file")
}

require_multipass() {
  command -v multipass >/dev/null 2>&1 || die "Multipass is not installed. Run ./scripts/check-multipass.sh for install guidance."
}

vm_exists() {
  local vm_name="$1"
  multipass info "$vm_name" >/dev/null 2>&1
}

vm_state() {
  local vm_name="$1"
  multipass info "$vm_name" 2>/dev/null | awk -F: '/^State:/ {gsub(/^[ \t]+|[ \t]+$/, "", $2); print $2; exit}'
}

confirm_or_exit() {
  local prompt="$1"
  if [[ "${ASSUME_YES:-0}" == "1" ]]; then
    return 0
  fi

  local reply
  read -r -p "$prompt [y/N] " reply
  [[ "$reply" =~ ^[Yy]([Ee][Ss])?$ ]] || die "cancelled"
}
