# Minicel

A documented, scriptable setup for turning a Mac mini into a local Vercel-like
deployment box for Next.js apps with Coolify.

## Target Architecture

```text
MacBook dev machine
  |
  | git push / Coolify API deploy / pnpm deploy:mini
  v
LAN DNS: *.mini.home.arpa
  |
  v
Mac mini
  |
  v
Multipass Ubuntu 24.04 LTS VM: coolify
  |
  v
Coolify + Docker Engine
  |
  +-- Next.js apps
  +-- PostgreSQL databases
  +-- Supabase later, after the basic loop works
```

The first milestone is deliberately small: get the Coolify dashboard reachable
from the MacBook. After that, reserve the VM IP, add LAN DNS, deploy a tiny
Next.js app, attach plain Postgres, and only then revisit Supabase.

## Quickstart

Run these on the Mac mini.

```sh
make check
make networks
NETWORK_INTERFACE=<ethernet-interface> make create-vm
make vm-ip
make coolify-command
```

Then run the printed Coolify installer command inside the Ubuntu VM:

```sh
multipass shell coolify
curl -fsSL https://cdn.coollabs.io/coolify/install.sh | sudo bash
```

When the installer finishes, open the printed Coolify URL from the MacBook,
usually `http://<coolify-vm-lan-ip>:8000`, and create the first admin account
immediately.

## Scripts

| Command | Purpose |
| --- | --- |
| `make check` | Check whether Multipass is installed and print install guidance. |
| `make networks` | List host network interfaces Multipass can bridge to. |
| `NETWORK_INTERFACE=<name> make create-vm` | Create or start the `coolify` Ubuntu 24.04 VM with a bridged NIC. |
| `make vm-ip` | Print the VM addresses known to Multipass and inside Ubuntu. |
| `make coolify-command` | Print the current Coolify install command for the VM. |
| `make install-autostart` | Install a per-user macOS LaunchAgent that starts the VM when you log in. |
| `make uninstall-autostart` | Remove the autostart LaunchAgent and wrapper script. |

Script defaults can be overridden with environment variables or an uncommitted
`.env` file. See `.env.example`.

## Restart Behavior

There are three startup layers:

- macOS starts the Multipass daemon at boot.
- `make install-autostart` starts the `coolify` VM when this macOS user logs in.
- Coolify's Docker containers use restart policies inside the VM.

This means a normal reboot followed by logging in should bring Coolify back at
`http://minicel.local:8000`. If you need the VM to start before any user logs
in, use a system LaunchDaemon instead of the per-user LaunchAgent.

## Network Naming

Use LAN hostnames under `mini.home.arpa`, for example:

```text
my-app.mini.home.arpa -> <Coolify VM LAN IP>
```

Avoid `.local` for app names because Apple Bonjour/mDNS uses it. The
`home.arpa` suffix is a special-use home networking domain defined by RFC 8375.

For a zero-router-config dashboard shortcut, the VM can advertise a single
Bonjour name such as:

```text
http://minicel.local:8000
```

Use that only as a convenience for the Coolify dashboard. Bonjour/mDNS does not
give wildcard app DNS, so deployed apps should still move to
`*.mini.home.arpa` through router DNS, Pi-hole, AdGuard, or dnsmasq.

## Safety Notes

- No private IPs or secrets are committed.
- Scripts require `NETWORK_INTERFACE` before creating a bridged VM.
- VM creation is confirmed interactively unless `ASSUME_YES=1` is set.
- Coolify installation is printed as a manual command by default because it
  installs Docker Engine and Coolify inside the VM.
- Prefer Ethernet for the Mac mini. Bridged VM networking over Wi-Fi can be less
  reliable.

## Docs

1. [Mac mini setup](docs/01-mac-mini-setup.md)
2. [Coolify install](docs/02-coolify-install.md)
3. [LAN DNS](docs/03-lan-dns.md)
4. [First Next.js app](docs/04-first-next-app.md)
5. [Deploy webhook](docs/05-deploy-webhook.md)
6. [Supabase later](docs/06-supabase-later.md)
7. [Troubleshooting](docs/troubleshooting.md)

## References Verified

- Multipass install docs: https://documentation.ubuntu.com/multipass/latest/how-to-guides/install-multipass/
- Multipass networks docs: https://documentation.ubuntu.com/multipass/latest/reference/command-line-interface/networks/
- Multipass launch docs: https://documentation.ubuntu.com/multipass/latest/reference/command-line-interface/launch/
- Coolify installation docs: https://coolify.io/docs/get-started/installation
- Coolify DNS docs: https://coolify.io/docs/knowledge-base/dns-configuration
- Coolify deploy API docs: https://coolify.io/docs/api-reference/api/operations/deploy-by-tag-or-uuid
- RFC 8375 for `home.arpa`: https://datatracker.ietf.org/doc/rfc8375/
