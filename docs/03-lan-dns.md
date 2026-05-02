# 03 - LAN DNS

Goal: route LAN hostnames like `my-app.mini.home.arpa` to the Coolify VM LAN IP.

## Naming Decision

Use:

```text
*.mini.home.arpa
```

Avoid:

```text
*.local
```

Apple Bonjour/mDNS uses `.local`, so app hostnames under `.local` can behave
surprisingly across Macs and iOS devices. `home.arpa` is reserved for home
networks by RFC 8375.

## Checklist

- [ ] Reserve the Coolify VM IP in DHCP or the router.
- [ ] Add a wildcard DNS record for `*.mini.home.arpa`.
- [ ] Point the wildcard to the Coolify VM LAN IP.
- [ ] Test resolution from the MacBook.
- [ ] Set matching FQDNs in Coolify apps.

## Router DNS

If your router supports local DNS overrides or wildcard records:

```text
*.mini.home.arpa -> <coolify-vm-lan-ip>
```

## Pi-hole, AdGuard, or dnsmasq

For dnsmasq-style configuration:

```text
address=/.mini.home.arpa/<coolify-vm-lan-ip>
```

Do not commit the real IP. Keep it in router/DNS config notes outside this repo.

## Test from the MacBook

```sh
dig +short test.mini.home.arpa
```

Expected result:

```text
<coolify-vm-lan-ip>
```

Then test HTTP after an app is deployed:

```sh
curl -I http://my-app.mini.home.arpa
```

## Coolify Domain Notes

Coolify generally expects app domains in FQDN URL format, for example:

```text
http://my-app.mini.home.arpa
```

For the local LAN phase, start with plain HTTP. Add HTTPS later if you decide to
use an internal CA, a real domain with split-horizon DNS, or DNS challenge based
certificates.
