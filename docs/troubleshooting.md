# Troubleshooting

## Multipass Is Missing

Run:

```sh
make check
```

Install using the official macOS package from Canonical, then verify:

```sh
multipass version
```

## `multipass networks` Shows No Useful Ethernet Interface

- Confirm the Mac mini is connected by Ethernet.
- Restart Multipass from the macOS menu bar app or reboot the Mac mini.
- Check the Multipass driver:

```sh
multipass get local.driver
```

On macOS, Multipass bridged/custom networking is supported with QEMU and
VirtualBox drivers.

## VM Exists But Is Not Reachable From the MacBook

Check status:

```sh
multipass list
multipass info coolify
make vm-ip
```

Then test from the MacBook:

```sh
ping <coolify-vm-lan-ip>
curl -I http://<coolify-vm-lan-ip>:8000
```

If only the Multipass management address appears, recreate the VM with the
correct bridged interface before investing more setup time.

## Coolify Installer Fails While Installing Docker

Coolify's automatic installer expects a supported Linux distro and Docker Engine,
not Docker from snap. For this project, use Ubuntu 24.04 LTS in Multipass.

Inside the VM:

```sh
lsb_release -a
docker --version
docker compose version
```

If Docker was installed via snap:

```sh
sudo snap remove docker
```

Then re-run the Coolify installer.

## Coolify Dashboard Is Not Reachable

Inside the VM:

```sh
sudo systemctl status docker
docker ps
sudo ss -ltnp | grep ':8000'
```

From the Mac mini:

```sh
curl -I http://<coolify-vm-lan-ip>:8000
```

From the MacBook:

```sh
curl -I http://<coolify-vm-lan-ip>:8000
```

If the Mac mini can reach it but the MacBook cannot, focus on bridged networking
and LAN firewall/router isolation.

## LAN DNS Does Not Resolve

From the MacBook:

```sh
dig +short test.mini.home.arpa
scutil --dns
```

Make sure the MacBook is using the router, Pi-hole, AdGuard, or dnsmasq server
where the wildcard record is configured.

## App Domain Resolves But Shows 404 or Bad Gateway

- Confirm the app domain in Coolify includes the protocol:

```text
http://my-app.mini.home.arpa
```

- Confirm the app is running in Coolify.
- Confirm the exposed port matches the app start command.
- Check app logs and proxy logs in the Coolify dashboard.

## `.local` Names Behave Strangely

Move the app name to `*.mini.home.arpa`. `.local` is used by mDNS/Bonjour on
Apple networks and can bypass or conflict with your normal DNS path.
