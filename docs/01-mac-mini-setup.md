# 01 - Mac Mini Setup

Goal: create an Ubuntu 24.04 LTS Multipass VM named `coolify` with bridged
networking so it can be reached from the MacBook on the LAN.

## Checklist

- [ ] Use Ethernet on the Mac mini if possible.
- [ ] Install Multipass.
- [ ] Confirm Multipass works.
- [ ] List bridgeable network interfaces.
- [ ] Create the `coolify` VM with the selected interface.
- [ ] Record the VM LAN IP outside this repo.

## Install Multipass

The official macOS install path is the Canonical `.pkg` installer:

https://canonical.com/multipass/install

After installing:

```sh
multipass version
```

This repo also has a checker:

```sh
make check
```

If you prefer Homebrew, the checker can run the cask installer after
confirmation:

```sh
./scripts/check-multipass.sh --install-with-homebrew
```

## Pick a Network Interface

List interfaces:

```sh
make networks
```

Pick the wired Ethernet interface when available. Multipass bridged networking
can work over Wi-Fi on some setups, but Ethernet is usually steadier for a
server-like VM.

## Create the VM

Create the VM:

```sh
NETWORK_INTERFACE=<interface-name> make create-vm
```

Example shape only:

```sh
NETWORK_INTERFACE=en0 make create-vm
```

Defaults:

- VM name: `coolify`
- Ubuntu image: `24.04`
- CPUs: `4`
- Memory: `6G`
- Disk: `80G`

Override them with environment variables:

```sh
VM_CPUS=6 VM_MEMORY=8G VM_DISK=120G NETWORK_INTERFACE=<interface-name> make create-vm
```

## Print the VM IP

```sh
make vm-ip
```

The VM can have more than one address. Use the LAN/bridged address for Coolify,
not the internal Multipass management address.

## Start After Reboot

Install the per-user macOS LaunchAgent:

```sh
make install-autostart
```

This starts the `coolify` VM when this macOS user logs in after a reboot. Once
the VM is running, Docker restarts the Coolify containers automatically.

Check the LaunchAgent:

```sh
launchctl print gui/$(id -u)/com.brianpattison.minicel.coolify-vm
tail -n 50 ~/.minicel/autostart.log
```

If the Mac mini must run Coolify before any user logs in, replace this with a
system LaunchDaemon.

Remove the autostart LaunchAgent and wrapper script:

```sh
make uninstall-autostart
```

The log file at `~/.minicel/autostart.log` is left in place for reference.

## Useful VM Commands

```sh
multipass list
multipass info coolify
multipass shell coolify
multipass stop coolify
multipass start coolify
```
