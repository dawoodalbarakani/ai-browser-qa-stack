# AI Browser QA Stack

Self-hosted foundation for AI-assisted browser testing, UX quality checks, remote Playwright MCP access, and visual regression workflows.

**Status:** early alpha — infrastructure foundation. The first implementation includes a remote MCP gateway, Playwright MCP, LiteLLM multi-provider routing, and Docker Compose. WebQA Agent, Syngrisi, and the English dashboard are tracked as integration milestones and are not yet bundled as a turnkey unified stack.

## Goals

- Remote Playwright MCP over HTTPS with gateway authentication.
- Provider-neutral model routing through LiteLLM (OpenAI, Anthropic, Gemini, and optional Ollama).
- Docker Compose deployment with private service networks and persistent volumes.
- A documented path to integrate WebQA Agent and Syngrisi without tightly coupling upstream releases.
- English-first operator documentation and dashboard integration.

## Architecture (phase 1)

```text
Remote MCP client
      |
   HTTPS :443
      |
    Caddy  ---- auth ----> Playwright MCP (private Docker network)
                                  |
                             browser egress

WebQA / future orchestrator ---> LiteLLM ---> OpenAI / Anthropic / Gemini
                                             `--> optional Ollama
```

Only Caddy publishes host ports. Playwright MCP and LiteLLM are not published directly.

## Quick start

Requirements: Docker Engine, Docker Compose v2, a DNS record pointing `MCP_DOMAIN` to this host, and ports 80/443 reachable for Caddy-managed TLS.

```bash
git clone https://github.com/dawoodalbarakani/ai-browser-qa-stack.git
cd ai-browser-qa-stack
cp .env.example .env
```

Edit `.env`:
- Set `MCP_DOMAIN` to your real DNS name.
- Set `MCP_USER` to a dedicated MCP username.
- Set provider API keys for the providers you will use.
- Set `LITELLM_MASTER_KEY` to a long random value.
- Set the image variables to tested, pinned image tags before production.

Generate a Caddy-compatible password hash and put the output in `MCP_PASSWORD_HASH`:

```bash
docker run --rm ${CADDY_IMAGE:-caddy:2-alpine} caddy hash-password --plaintext 'REPLACE_WITH_A_LONG_PASSWORD'
```

Then validate and start:

```bash
docker compose config --quiet
docker compose up -d
docker compose ps
docker compose logs -f caddy playwright-mcp litellm
```

Remote MCP endpoint:

```text
https://<MCP_DOMAIN>/mcp
```

The endpoint uses HTTP Basic authentication at Caddy. Configure your MCP client to send the matching `Authorization: Basic ...` header. See [remote MCP client configuration](mcp/client-config.example.json).

## Model routing

LiteLLM exposes provider aliases defined in [litellm/config.yaml](litellm/config.yaml):
- `qa-openai`
- `qa-anthropic`
- `qa-gemini`
- `qa-ollama` (requires the optional local profile)

Update the upstream model identifiers to models enabled for your accounts. The aliases are examples, not a guarantee that a particular model is available in every region or account.

LiteLLM is internal-only. Future WebQA integration should use its internal URL `http://litellm:4000/v1` and a dedicated virtual key rather than exposing the LiteLLM admin key to browser clients.

## Optional local model

```bash
docker compose --profile local up -d ollama
docker compose exec ollama ollama pull llama3.2
```

The local alias is intended for experimentation. For production, size the host and model to the required context and vision capabilities.

## Project status

See [ROADMAP.md](ROADMAP.md) for implementation milestones and [docs/architecture.md](docs/architecture.md) for the service boundaries.

## Security notes

- Never commit `.env`, API keys, passwords, or test credentials.
- Do not publish Playwright MCP or LiteLLM ports.
- Restrict browser egress to approved test targets in production; browser automation can be abused to reach internal services if network egress is unrestricted.
- Use dedicated staging accounts and ephemeral browser sessions.
- Review [docs/security.md](docs/security.md) before exposing the endpoint.

## License

Apache-2.0. See [LICENSE](LICENSE).
