# Architecture

## Phase 1: remote browser MCP and model routing

| Service | Responsibility | Public exposure |
|---|---|---|
| Caddy | TLS termination, Basic Auth, reverse proxy | TCP 80/443, UDP 443 |
| Playwright MCP | Browser navigation and interaction tools | None; Caddy only |
| LiteLLM | OpenAI-compatible multi-provider model API | None |
| Ollama | Optional local inference profile | None |

### Networks

- `edge`: Caddy's public-facing network.
- `mcp_private`: internal network shared by Caddy and Playwright MCP.
- `browser_egress`: outbound network for browser navigation. It is not published.
- `model_egress`: outbound network for LiteLLM and optional Ollama.

The browser egress network is not an SSRF firewall. Production deployments should add an egress proxy/firewall and allowlist approved test hosts. Deny cloud metadata addresses and private/internal ranges unless explicitly required.

### Planned integrations

1. WebQA Agent: AI test orchestration, execution workers, test history, API integration. Preserve its upstream Compose deployment and integrate LiteLLM via its OpenAI-compatible base URL.
2. Syngrisi: visual baselines, screenshot comparison, review workflow, and artifact storage.
3. English operator dashboard: integrate or localize the orchestration UI. Do not assume WebQA's upstream dashboard has an English locale until verified in the selected release.

These are future milestones; this repository's first Compose profile intentionally does not claim to ship them yet.
