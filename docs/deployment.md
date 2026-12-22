# Deployment

## Requirements

- Linux host with Docker Engine and Docker Compose v2.
- DNS A/AAAA records for `MCP_DOMAIN`, `SYNGRISI_DOMAIN`, `WEBQA_DOMAIN`, `DASHBOARD_DOMAIN`, and `WEBQA_MCP_DOMAIN` pointing to this host.
- Inbound TCP 80/443 and UDP 443 if HTTP/3 is desired.
- Outbound HTTPS access for model providers, npm registry during Syngrisi build, GitHub during WebQA build, and browser test targets.

## Coolify deployment

When deploying behind Coolify's managed Traefik proxy, keep the `caddy` service disabled (it is assigned the `standalone` profile). Do not publish host ports 80/443 from application containers. Configure the Compose application domains in Coolify by service name:

- `dashboard`: `https://browser.momken.com`
- `webqa-fe`: dedicated WebQA hostname
- `syngrisi`: dedicated visual-regression hostname
- `playwright-mcp`: dedicated MCP hostname, protected by an authentication layer before exposing it
- `webqa-mcp`: optional dedicated MCP hostname; enable only after creating and configuring the WebQA API key

Set all required environment variables in the Coolify application's Environment Variables panel. Do not commit `.env` or secret values. The current stack expects provider keys, LiteLLM master key, Syngrisi session key, WebQA database password, and WebQA LiteLLM virtual key. Confirm the additional Compose-file support in your Coolify version before adding `compose.webqa.yaml`; if unavailable, deploy the core stack and WebQA overlay as separate Compose resources on shared private networks.

## Bootstrap

```bash
cp .env.example .env
```

Configure all five domains, ACME email, credentials, provider keys, and tested image tags. Generate independent Caddy password hashes for MCP and operator access:

```bash
docker run --rm caddy:2-alpine caddy hash-password --plaintext 'YOUR_MCP_PASSWORD'
docker run --rm caddy:2-alpine caddy hash-password --plaintext 'YOUR_OPERATOR_PASSWORD'
```

Generate independent secrets (run once per value and paste the output into `.env`):

```bash
printf 'LITELLM_MASTER_KEY=sk-%s\n' "$(openssl rand -hex 32)"
printf 'SYNGRISI_SESSION_STORE_KEY=%s\n' "$(openssl rand -hex 32)"
printf 'WEBQA_DB_PASSWORD=%s\n' "$(openssl rand -hex 24)"
```

For WebQA, also create a dedicated LiteLLM virtual key as described in [webqa.md](webqa.md).

## Start the core stack

```bash
docker compose config --quiet
docker compose build syngrisi
docker compose up -d
```

## Start the full platform including WebQA and English dashboard

```bash
docker compose -f compose.yaml -f compose.webqa.yaml config --quiet
docker compose -f compose.yaml -f compose.webqa.yaml build
docker compose -f compose.yaml -f compose.webqa.yaml up -d
docker compose -f compose.yaml -f compose.webqa.yaml ps
```

## Endpoints

- English operator dashboard: `https://<DASHBOARD_DOMAIN>`
- WebQA Agent: `https://<WEBQA_DOMAIN>`
- Syngrisi visual testing UI: `https://<SYNGRISI_DOMAIN>`
- Remote Playwright MCP: `https://<MCP_DOMAIN>/mcp`
- Remote WebQA MCP: `https://<WEBQA_MCP_DOMAIN>/mcp` (optional; requires a WebQA API key and the `webqa-mcp` profile)

## Optional Ollama

```bash
docker compose --profile local up -d ollama
docker compose exec ollama ollama pull llama3.2
```

## Operations

Use the same Compose file list for all operations after enabling WebQA:

```bash
docker compose -f compose.yaml -f compose.webqa.yaml ps
docker compose -f compose.yaml -f compose.webqa.yaml logs --tail=200
docker compose -f compose.yaml -f compose.webqa.yaml restart
docker compose -f compose.yaml -f compose.webqa.yaml down
```

Do not use `docker compose down -v` unless intentionally deleting all persistent data.

## Backups

Back up MongoDB, PostgreSQL, and the `syngrisi_images`, `syngrisi_backups`, and `webqa_shared` volumes together. Back up Redis only if its persistence is required by your operational policy. Test restores before production use.

## Troubleshooting

- TLS fails: verify all DNS records and inbound ports 80/443; inspect Caddy logs.
- MCP returns 401: check MCP Basic Auth credentials and regenerate the Caddy hash.
- Syngrisi is unavailable: inspect application logs and confirm MongoDB health.
- WebQA is unavailable: inspect backend logs and confirm PostgreSQL and Redis health.
- WebQA model calls fail: check the virtual key, LiteLLM model aliases, and provider credentials.
- Visual checks fail to upload: verify the SDK URL, Syngrisi project API key, and runner connectivity.
