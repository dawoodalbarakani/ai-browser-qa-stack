# AI Browser QA Stack

Self-hosted platform foundation for AI-assisted browser testing, remote Playwright MCP, multi-provider model routing, and visual regression.

**Status:** early alpha. The Compose stack now includes Caddy, remote Playwright MCP, LiteLLM, and Syngrisi with MongoDB-backed visual artifact storage. WebQA Agent orchestration and the English unified dashboard remain planned integration work; this is not yet a fully unified turnkey QA product.

## Features

- Remote Playwright MCP over HTTPS with gateway Basic Auth.
- LiteLLM model routing for OpenAI, Anthropic, Gemini, and optional Ollama.
- Syngrisi visual regression UI, baselines, diffs, and Playwright SDK integration.
- Docker Compose deployment with private database networks and persistent volumes.
- English operator documentation.

## Architecture

```text
MCP client --HTTPS--> Caddy --auth--> Playwright MCP --browser egress--> target sites
                          |
                          +--HTTPS--> Syngrisi UI --> MongoDB (private)
                                         ^
                                         |
                                Playwright SDK tests

Future WebQA orchestration --> LiteLLM --> model providers
```

Only Caddy publishes host ports. Playwright MCP, LiteLLM, and MongoDB are not published directly.

## Quick start

Requirements: Docker Engine, Docker Compose v2, DNS records for both public hostnames, and inbound TCP 80/443 (UDP 443 optional).

```bash
git clone https://github.com/dawoodalbarakani/ai-browser-qa-stack.git
cd ai-browser-qa-stack
cp .env.example .env
```

Edit `.env`:
- Set `MCP_DOMAIN` and `SYNGRISI_DOMAIN` to DNS names pointing to this host.
- Set `ACME_EMAIL` and `MCP_USER`.
- Set `MCP_PASSWORD_HASH` and a unique `LITELLM_MASTER_KEY`.
- Set a long random `SYNGRISI_SESSION_STORE_KEY`.
- Add provider API keys as required.
- Pin all images and the Syngrisi npm version to tested releases before production.

Generate the MCP password hash:

```bash
docker run --rm caddy:2-alpine caddy hash-password --plaintext 'REPLACE_WITH_A_LONG_PASSWORD'
```

Validate and launch:

```bash
docker compose config --quiet
docker compose build syngrisi
docker compose up -d
docker compose ps
docker compose logs -f caddy playwright-mcp litellm syngrisi syngrisi-db
```

Endpoints:
- Remote MCP: `https://<MCP_DOMAIN>/mcp`
- Syngrisi UI: `https://<SYNGRISI_DOMAIN>`

See [docs/deployment.md](docs/deployment.md), [docs/syngrisi.md](docs/syngrisi.md), [docs/architecture.md](docs/architecture.md), and [docs/security.md](docs/security.md).

## Model routing

LiteLLM exposes the aliases in [litellm/config.yaml](litellm/config.yaml): `qa-openai`, `qa-anthropic`, `qa-gemini`, and optional `qa-ollama`. The identifiers are examples; use model IDs enabled for your accounts.

## Security

- Never commit `.env`, API keys, test credentials, or Syngrisi API keys.
- Do not publish Playwright MCP, LiteLLM, or MongoDB ports.
- Restrict browser egress to approved test targets in production; the Docker bridge is not an SSRF firewall.
- Keep MongoDB on its internal network and do not attach untrusted services to it.
- Keep visual baseline auto-accept disabled in CI until a human approval policy is defined.

## Roadmap

See [ROADMAP.md](ROADMAP.md). WebQA Agent integration and the English unified dashboard are still pending.

## License

Apache-2.0. See [LICENSE](LICENSE).
