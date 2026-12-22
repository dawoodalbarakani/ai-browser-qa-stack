# Architecture

## Services

| Service | Responsibility | Public exposure |
|---|---|---|
| Caddy | TLS termination, gateway authentication, reverse proxy | TCP 80/443, UDP 443 |
| English dashboard | Operator links and live service checks | Caddy only |
| Playwright MCP | Remote browser navigation and interaction | Caddy only |
| LiteLLM | OpenAI-compatible multi-provider model API | Internal only |
| WebQA backend | AI test orchestration and job management | Internal API network only |
| WebQA frontend | Test cases, schedules, execution history, API keys | Caddy only |
| WebQA MCP | Remote Streamable HTTP tools for running tests and reading reports | Caddy only; optional profile |
| WebQA PostgreSQL | WebQA persistence | Internal only |
| WebQA Redis | Progress cache and queue-related state | Internal only |
| Syngrisi | Visual regression UI, baselines, diffs and review | Caddy only |
| MongoDB | Syngrisi persistence | Internal only |
| Ollama | Optional local model profile | Internal only |

## Networks

- `edge`: Caddy, dashboard, and frontends.
- `mcp_private`: internal network shared by Caddy and Playwright MCP.
- `browser_egress`: outbound network for browser navigation.
- `model_egress`: outbound network for LiteLLM and optional Ollama provider access.
- `litellm_private`: internal-only network shared by LiteLLM, WebQA, and the dashboard health proxy.
- `syngrisi_data`: internal-only network for Syngrisi and MongoDB.
- `webqa_data`: internal-only network for the WebQA backend, PostgreSQL, and Redis.
- `webqa_api_private`: internal-only application network shared by the WebQA backend, frontend, MCP service, and dashboard health proxy; frontends do not receive direct database-network access.

The browser egress network is not an SSRF firewall. Production deployments should add an egress proxy/firewall and allowlist approved test hosts. Deny cloud metadata addresses and private/internal ranges unless explicitly required.

## WebQA execution boundary

The upstream Docker Compose setup mounts the Docker socket into the backend. This project intentionally avoids that host-level privilege. WebQA runs its agent as a local subprocess in the restricted backend container, with capability dropping and resource limits. This is suitable only for trusted operators on a single host; it is not a hardened multi-tenant sandbox.

## Persistent data

- `caddy_data`, `caddy_config`: TLS certificates and Caddy state.
- `syngrisi_images`: visual screenshots, baselines and diffs.
- `syngrisi_backups`: Syngrisi backup files.
- `syngrisi_mongodb`: MongoDB database.
- `webqa_postgres`: WebQA database.
- `webqa_redis`: Redis append-only data.
- `webqa_shared`: WebQA reports and execution artifacts.
- `ollama_data`: optional local model data.

## Model routing

WebQA calls LiteLLM through its OpenAI-compatible endpoint and uses restricted virtual keys. Provider credentials remain in LiteLLM; WebQA receives only a virtual key scoped to the configured model aliases.
