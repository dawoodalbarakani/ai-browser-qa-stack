# Deployment

## Requirements

- Linux host with Docker Engine and Docker Compose v2.
- DNS A/AAAA records for `MCP_DOMAIN` and `SYNGRISI_DOMAIN` pointing to the host.
- Inbound TCP 80/443 and UDP 443 if HTTP/3 is desired.
- Outbound HTTPS access for model providers, npm registry during Syngrisi build, and browser test targets.

## Bootstrap

```bash
cp .env.example .env
```

Configure hostnames, ACME email, credentials, provider keys, and tested image tags. Generate the MCP password hash:

```bash
docker run --rm caddy:2-alpine caddy hash-password --plaintext 'YOUR_LONG_PASSWORD'
```

Set `MCP_PASSWORD_HASH` to the resulting hash. Generate independent long random values for `LITELLM_MASTER_KEY` and `SYNGRISI_SESSION_STORE_KEY`.

Validate and start:

```bash
docker compose config --quiet
docker compose build syngrisi
docker compose up -d
docker compose ps
docker compose logs -f caddy playwright-mcp litellm syngrisi syngrisi-db
```

## Endpoints

- Remote MCP: `https://<MCP_DOMAIN>/mcp`
- Syngrisi visual testing UI: `https://<SYNGRISI_DOMAIN>`

Complete Syngrisi's first-run setup, create a project, and generate a project API key. Follow [Syngrisi integration](syngrisi.md) to configure Playwright SDK tests.

## Optional Ollama

```bash
docker compose --profile local up -d ollama
docker compose exec ollama ollama pull llama3.2
```

## Operations

```bash
docker compose ps
docker compose logs --tail=200 caddy playwright-mcp litellm syngrisi syngrisi-db
docker compose restart
docker compose down
```

Do not use `docker compose down -v` unless intentionally deleting all persistent data.

## Backups

Back up MongoDB and the `syngrisi_images` and `syngrisi_backups` volumes together. Test restores before production use.

## Troubleshooting

- TLS fails: verify both DNS records and inbound ports 80/443; inspect Caddy logs.
- MCP returns 401: check Basic Auth credentials and regenerate the Caddy hash.
- Syngrisi is unavailable: inspect application logs and confirm its MongoDB healthcheck is passing.
- Visual checks fail to upload: verify the SDK URL, project API key, and that the runner can reach Syngrisi.
- Provider calls fail: inspect LiteLLM logs and confirm the provider key and model ID.
