# 04 - First Next.js App

Goal: deploy the smallest useful Next.js app through Coolify before adding
databases or Supabase.

## App Checklist

- [ ] Coolify dashboard is reachable from the MacBook.
- [ ] DNS wildcard points `*.mini.home.arpa` to the Coolify VM LAN IP.
- [ ] A tiny Next.js app exists in Git.
- [ ] Coolify can access the repository.
- [ ] App deploys and serves over HTTP on the LAN.

## Suggested First App

Use a plain Next.js app that can build without secrets:

```sh
pnpm create next-app@latest mini-smoke-test
cd mini-smoke-test
pnpm build
```

Push it to whichever Git provider or local Git remote Coolify can access.

## Coolify Resource Shape

In Coolify:

- Create a project such as `minicel`.
- Add an application from Git.
- Select the Next.js/Nixpacks style build path if Coolify detects it correctly.
- Use a LAN domain such as `http://smoke.mini.home.arpa`.
- Deploy.

If auto-detection is not right, make the commands explicit:

```text
Install command: pnpm install --frozen-lockfile
Build command: pnpm build
Start command: pnpm start
Port: 3000
```

## Verify

From the MacBook:

```sh
dig +short smoke.mini.home.arpa
curl -I http://smoke.mini.home.arpa
```

Success means the core loop works:

```text
Git -> Coolify -> Docker container -> Coolify proxy -> LAN DNS -> MacBook
```

Add plain Postgres only after this works.
