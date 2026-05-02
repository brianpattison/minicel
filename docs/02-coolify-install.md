# 02 - Coolify Install

Goal: install Coolify inside the `coolify` Ubuntu VM and reach the dashboard
from the MacBook.

## What Coolify Expects

Coolify's official quick installer expects a Linux server with SSH access and a
supported 64-bit architecture. For Ubuntu, the automatic installer supports LTS
versions including 24.04.

The installer installs Docker Engine, configures `/data/coolify`, creates SSH
keys used by Coolify, and starts Coolify.

Docker installed via snap is not supported by Coolify.

## Print the Install Command

From the Mac mini:

```sh
make coolify-command
```

## Run the Installer Manually

Open a shell in the VM:

```sh
multipass shell coolify
```

Run the official installer inside the VM:

```sh
curl -fsSL https://cdn.coollabs.io/coolify/install.sh | sudo bash
```

When it finishes, the installer should print a URL like:

```text
http://<server-ip>:8000
```

Use the VM LAN IP from `make vm-ip` if the printed address is not reachable from
the MacBook.

## First Login

- [ ] Open `http://<coolify-vm-lan-ip>:8000` from the MacBook.
- [ ] Create the first admin account immediately.
- [ ] Store credentials in your password manager, not in this repo.
- [ ] Leave public exposure and TLS for a later milestone.

## Post-Install Checks

Inside the VM:

```sh
docker --version
docker compose version
sudo systemctl status docker
```

From the MacBook:

```sh
curl -I http://<coolify-vm-lan-ip>:8000
```
