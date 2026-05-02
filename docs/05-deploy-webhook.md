# 05 - Deploy Webhook

Goal: eventually run something like `pnpm deploy:mini` from a Next.js project to
trigger a Coolify deployment.

## Recommended First Version

Use Coolify's API deploy endpoint with an API token and an application UUID.

Coolify's API supports deploying by resource UUID:

```sh
curl -X GET \
  "$COOLIFY_URL/api/v1/deploy?uuid=$COOLIFY_APP_UUID&force=false" \
  -H "Authorization: Bearer $COOLIFY_API_TOKEN"
```

Some Coolify versions also accept a POST request with JSON. Keep the script
small and verify against the API page in your installed Coolify before depending
on it.

## Project `.env.local` Example

Do not commit this:

```sh
COOLIFY_URL=http://coolify.mini.home.arpa:8000
COOLIFY_APP_UUID=<application-uuid>
COOLIFY_API_TOKEN=<api-token>
```

## Package Script Shape

In a Next.js project:

```json
{
  "scripts": {
    "deploy:mini": "node scripts/deploy-mini.mjs"
  }
}
```

Minimal deploy script shape:

```js
const required = ["COOLIFY_URL", "COOLIFY_APP_UUID", "COOLIFY_API_TOKEN"];
for (const key of required) {
  if (!process.env[key]) {
    throw new Error(`Missing ${key}`);
  }
}

const url = new URL("/api/v1/deploy", process.env.COOLIFY_URL);
url.searchParams.set("uuid", process.env.COOLIFY_APP_UUID);
url.searchParams.set("force", "false");

const response = await fetch(url, {
  headers: {
    Authorization: `Bearer ${process.env.COOLIFY_API_TOKEN}`,
  },
});

if (!response.ok) {
  throw new Error(`Coolify deploy failed: ${response.status} ${await response.text()}`);
}

console.log(await response.text());
```

## Checklist

- [ ] Create a Coolify API token.
- [ ] Get the application UUID.
- [ ] Store token and UUID in the app's uncommitted env file.
- [ ] Trigger a deploy from the terminal.
- [ ] Confirm the deployment appears in Coolify.
- [ ] Only then polish this into reusable project tooling.
