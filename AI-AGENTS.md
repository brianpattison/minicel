# AI Agent Instructions

## Coolify API Access

Coolify API connection details are stored outside the repository at:

```bash
~/.minicel/coolify-api.env
```

Load that file when you need to call the Coolify API. It defines:

- `COOLIFY_URL`: the Coolify instance URL
- `COOLIFY_API_TOKEN`: the bearer token for API requests

Never print, paste, commit, or log the API token. Do not copy the token into this
file or any repository file.

Before using an endpoint you do not already know, check the latest official
Coolify API docs:

- API authorization: <https://coolify.io/docs/api-reference/authorization>
- LLM-friendly authorization Markdown: <https://coolify.io/docs/api-reference/authorization.md>
- API reference index: <https://coolify.io/docs/api-reference/api/>
- Endpoint pages: `https://coolify.io/docs/api-reference/api/operations/<operation-id>`

Prefer the live docs over remembered endpoint shapes because Coolify's API
surface changes over time. Some docs pages provide a `.md` version for agents,
but not every API page does; if a Markdown URL returns `404`, use the normal
HTML docs page.

Use this pattern for shell-based API calls:

```bash
set -euo pipefail
set -a
. "$HOME/.minicel/coolify-api.env"
set +a

raw="${COOLIFY_URL%/}"
case "$raw" in
  */api/v1) COOLIFY_API_BASE="$raw" ;;
  */api) COOLIFY_API_BASE="$raw/v1" ;;
  *) COOLIFY_API_BASE="$raw/api/v1" ;;
esac

curl -sS \
  -H "Authorization: Bearer ${COOLIFY_API_TOKEN}" \
  -H "Accept: application/json" \
  "${COOLIFY_API_BASE}/projects"
```

Useful read-only checks:

```bash
curl -sS -H "Authorization: Bearer ${COOLIFY_API_TOKEN}" \
  -H "Accept: application/json" \
  "${COOLIFY_API_BASE}/version"

curl -sS -H "Authorization: Bearer ${COOLIFY_API_TOKEN}" \
  -H "Accept: application/json" \
  "${COOLIFY_API_BASE}/servers"

curl -sS -H "Authorization: Bearer ${COOLIFY_API_TOKEN}" \
  -H "Accept: application/json" \
  "${COOLIFY_API_BASE}/projects"
```

When testing access, print only HTTP status codes, response sizes, or harmless
JSON shape summaries. Avoid dumping full responses unless the data has been
reviewed for secrets.

The connection was verified with `GET /version`, `GET /servers`, and
`GET /projects`, all returning HTTP `200`.
