# 06 - Supabase Later

Goal: avoid starting with Supabase. First prove apps, DNS, deploys, and plain
Postgres work.

## Why Later

Supabase is a stack, not just a database. It adds Auth, Realtime, Storage, APIs,
Studio, and several containers. That is useful, but it also makes first-boot
debugging much noisier.

## First Database Milestone

Use Coolify's PostgreSQL resource first:

- [ ] Create a Postgres database in Coolify.
- [ ] Attach it to the tiny Next.js app.
- [ ] Run migrations from the app's deploy process or manually.
- [ ] Confirm backups and restore notes.
- [ ] Confirm the app can reconnect after VM restart.

## Supabase Readiness Checklist

Consider Supabase only after:

- [ ] The Coolify dashboard survives Mac mini and VM restarts.
- [ ] LAN DNS is stable.
- [ ] At least one Next.js app deploys repeatably.
- [ ] Plain Postgres works with backups.
- [ ] You know the RAM and disk headroom of the Mac mini.
- [ ] You have a rollback plan.

## Later Options

Possible paths:

- Deploy Coolify's one-click Supabase service if it fits your needs.
- Deploy an upstream Supabase Docker Compose stack as a custom service.
- Keep plain Postgres in Coolify and use app-level auth/storage alternatives.

Do not migrate production-like data into Supabase until backup and restore are
tested.
