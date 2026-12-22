# Deployment

## Requirements

- Linux host with Docker Engine and Docker Compose v2.
- DNS A/AAAA record for `MCP_DOMAIN` pointing to the host.
- Inbound TCP 80/443 and UDP 443 if HTTP/3 is desired.
- Outbound HTTPS access for model providers and browser test targets.

## Bootstrap

```bash
cp .env.example .env
```

Edit `.env` and set:
- `MCP_DOMAIN`
- `MCP_USER`
- `MCP_PASSWORD_HASH`
- `LITELLM_MASTER_KEY`
- provider keys
- tested image tags/digests

Generate the password hash:

```bash
docker run --rm caddy:2-alpine caddy hash-password --plaintext 'YOUR_LONG_PASSWORD'
```

Copy the resulting hash into `MCP_PASSWORD_HASH`. Do not put the plaintext password in `.env`.

Validate and start:

```bash
docker compose config --quiet
docker compose up -d
docker compose ps
docker compose logs -f caddy playwright-mcp litellm
```

## Remote endpoint

`https://<MCP_DOMAIN>/mcp`

Configure the MCP client with an HTTP Basic Authorization header. For username `qa-agent` and password `YOUR_LONG_PASSWORD`, the header value is `Basic ` followed by the Base64 encoding of `qa-agent:YOUR_LONG_PASSWORD`. Generate it locally:

```bash
printf '%s' 'qa-agent:YOUR_LONG_PASSWORD' | base64
```

Do not commit the generated header or password.

## Optional Ollama

```bash
docker compose --profile local up -d ollama
docker compose exec ollama ollama pull llama3.2
```

## Operations

```bash
docker compose ps
docker compose logs --tail=200 caddy playwright-mcp litellm
docker compose restart
docker compose down
```

Do not use `docker compose down -v` unless intentionally deleting all persistent data.

## Troubleshooting

- TLS fails: verify DNS and inbound ports 80/443, and inspect `docker compose logs caddy`.
- MCP returns 401: check the Basic Auth username/password and regenerate the Caddy hash if needed.
- MCP cannot reach browser service: check both services are attached to `mcp_private` and inspect Playwright MCP logs.
- Provider calls fail: inspect LiteLLM logs and confirm the provider key, model ID, and provider account access.
