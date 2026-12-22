# Architecture

## Current services

| Service | Responsibility | Public exposure |
|---|---|---|
| Caddy | TLS termination, MCP Basic Auth, reverse proxy | TCP 80/443, UDP 443 |
| Playwright MCP | Remote browser navigation and interaction | None; Caddy only |
| LiteLLM | OpenAI-compatible multi-provider model API | None |
| Syngrisi | Visual regression UI, baselines, diffs and review | None; Caddy only |
| MongoDB | Syngrisi persistence | None; internal network only |
| Ollama | Optional local model profile | None |

## Networks

- `edge`: Caddy and Syngrisi reverse-proxy connectivity.
- `mcp_private`: internal network shared by Caddy and Playwright MCP.
- `browser_egress`: outbound network for browser navigation.
- `model_egress`: outbound network for LiteLLM and optional Ollama.
- `syngrisi_data`: internal-only network for Syngrisi and MongoDB.

The browser egress network is not an SSRF firewall. Production deployments should add an egress proxy/firewall and allowlist approved test hosts. Deny cloud metadata addresses and private/internal ranges unless explicitly required.

## Persistent data

- `caddy_data`, `caddy_config`: TLS certificates and Caddy state.
- `syngrisi_images`: visual screenshots, baselines and diffs.
- `syngrisi_backups`: Syngrisi backup files.
- `syngrisi_mongodb`: MongoDB database.
- `ollama_data`: optional local model data.

## Planned integrations

1. WebQA Agent: AI test orchestration, execution workers, test history, and API integration. Its upstream Compose stack currently mounts the Docker socket into the backend to create per-job agent containers; this requires a deliberate isolation and authorization design before integration.
2. Route WebQA model calls through LiteLLM with a dedicated virtual key.
3. English unified dashboard: localize the orchestration UI or build an English control plane. Do not assume the selected upstream release has an English locale.

These are not yet part of the running Compose stack.
