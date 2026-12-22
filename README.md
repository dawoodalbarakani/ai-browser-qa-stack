# AI Browser QA Stack

Self-hosted platform for AI-assisted browser testing, remote Playwright MCP, multi-provider model routing, visual regression, and an English operator console.

**Status:** early alpha. The repository integrates Caddy, Playwright MCP, LiteLLM, Syngrisi, and an optional WebQA Agent deployment. The English dashboard is an operator control center; the upstream WebQA application itself may still contain Chinese-language UI labels.

## Features

- Remote Playwright MCP over HTTPS with gateway Basic Auth.
- Optional remote WebQA MCP server exposing AI test execution, status, reports, and project tools over Streamable HTTP.
- LiteLLM routing for OpenAI, Anthropic, Gemini, and optional Ollama.
- Syngrisi visual regression UI, baselines, diffs, and Playwright SDK integration.
- Optional WebQA Agent test orchestration, PostgreSQL, and Redis.
- English operator dashboard with live health checks and service links.
- Docker Compose deployment with private database networks and persistent volumes.
- No host Docker socket mounted into the application containers.

## Architecture

```text
MCP client --> Caddy --> Playwright MCP --> browser egress
                  |
                  +--> English operator dashboard
                  +--> WebQA MCP (optional, Streamable HTTP)
                  +--> WebQA frontend --> WebQA backend --> PostgreSQL + Redis
                  |                           |
                  |                           +--> LiteLLM --> AI providers
                  +--> Syngrisi --> MongoDB + visual artifact volumes

Playwright test runner --> Syngrisi Playwright SDK --> visual checks
```

## Quick start

Requirements: Docker Engine and Docker Compose v2. For standalone deployment, configure DNS for the five public hostnames and allow inbound TCP 80/443 (UDP 443 optional). For Coolify, use Coolify's managed proxy and configure service domains there; do not publish host ports from this stack.

```bash
git clone https://github.com/dawoodalbarakani/ai-browser-qa-stack.git
cd ai-browser-qa-stack
cp .env.example .env
```

Configure `.env`:
- For standalone Caddy deployment, set `MCP_DOMAIN`, `SYNGRISI_DOMAIN`, `WEBQA_DOMAIN`, `DASHBOARD_DOMAIN`, and `WEBQA_MCP_DOMAIN`.
- For Coolify deployment, leave the optional `caddy` service disabled (default) and configure Coolify service domains: `dashboard` → `https://browser.momken.com`, `webqa-fe` → your chosen WebQA hostname, `syngrisi` → your chosen visual-testing hostname, and optionally `playwright-mcp` / `webqa-mcp` → dedicated MCP hostnames. Keep Coolify's proxy as the only public ingress.
- Set the MCP and operator Basic Auth users/password hashes.
- Set `LITELLM_MASTER_KEY`, `SYNGRISI_SESSION_STORE_KEY`, and `WEBQA_DB_PASSWORD`.
- Add provider API keys and generate a restricted `WEBQA_LLM_API_KEY` virtual key (see [docs/webqa.md](docs/webqa.md)).
- Pin container image tags/digests and `WEBQA_COMMIT` to reviewed versions before production.

Generate two independent Caddy password hashes (one for MCP clients and one for operator access):

```bash
docker run --rm caddy:2-alpine caddy hash-password --plaintext 'YOUR_MCP_PASSWORD'
docker run --rm caddy:2-alpine caddy hash-password --plaintext 'YOUR_OPERATOR_PASSWORD'
```

Validate and launch the complete stack directly with Docker Compose:

```bash
docker compose -f compose.yaml -f compose.webqa.yaml config --quiet
docker compose -f compose.yaml -f compose.webqa.yaml build
docker compose -f compose.yaml -f compose.webqa.yaml up -d
docker compose -f compose.yaml -f compose.webqa.yaml ps
```

For Coolify, create a Docker Compose application from this repository, set the Compose file to `compose.yaml` and add `compose.webqa.yaml` as the additional Compose file if your Coolify version supports multiple Compose files. Otherwise use the core stack first and add the WebQA overlay as a separate Coolify service/application. The Caddy service is disabled unless the `standalone` profile is enabled, so Coolify's proxy owns ports 80/443.

Endpoints:
- English operator dashboard: `https://<DASHBOARD_DOMAIN>`
- WebQA Agent: `https://<WEBQA_DOMAIN>`
- Syngrisi visual testing: `https://<SYNGRISI_DOMAIN>`
- Remote Playwright MCP: `https://<MCP_DOMAIN>/mcp`
- Optional WebQA MCP: `https://<WEBQA_MCP_DOMAIN>/mcp` (enable after creating a WebQA API key)

Create and restore state backups with `bash scripts/backup.sh` and the guarded procedure in [backup and restore](docs/backup-restore.md). Keep encrypted off-host copies.

Read the [operations and troubleshooting guide](docs/operations.md) for health checks, logs, resource limits, and upgrade checks.

Try the [runnable Playwright + Syngrisi visual example](examples/visual-playwright/README.md). Read [deployment](docs/deployment.md), [WebQA integration](docs/webqa.md), [Syngrisi integration](docs/syngrisi.md), [architecture](docs/architecture.md), and [security](docs/security.md).

## Model routing

LiteLLM exposes the aliases in [litellm/config.yaml](litellm/config.yaml): `qa-openai`, `qa-anthropic`, `qa-gemini`, and optional `qa-ollama`. WebQA uses an OpenAI-compatible base URL and a dedicated LiteLLM virtual key.

## Security

- Never commit `.env`, API keys, test credentials, or Syngrisi API keys.
- Do not publish Playwright MCP, LiteLLM, PostgreSQL, Redis, or MongoDB ports.
- The WebQA backend does not receive the host Docker socket. Its local subprocess mode is intended for trusted operators only, not hostile multi-tenant workloads.
- Restrict browser egress to approved test targets; Docker bridge networks are not SSRF firewalls.
- Keep MongoDB on its internal network and do not attach untrusted services to it.
- Keep visual baseline auto-accept disabled until a human approval policy is defined.

## Roadmap

See [ROADMAP.md](ROADMAP.md).

## License

Apache-2.0. See [LICENSE](LICENSE) and [third-party notices](THIRD_PARTY_NOTICES.md).
