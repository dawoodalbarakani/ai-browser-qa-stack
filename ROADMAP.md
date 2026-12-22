# Roadmap

## Phase 1 — foundation (in progress)

- [x] Public repository and Apache-2.0 license metadata.
- [x] Docker Compose foundation for Caddy, remote Playwright MCP, and LiteLLM.
- [x] Multi-provider routing examples.
- [x] Remote MCP client example and security/deployment documentation.
- [ ] Validate the selected upstream image tags and MCP transport against a clean Docker host.
- [ ] Add automated Compose and Caddy configuration validation.

## Phase 2 — AI test orchestration

- [ ] Integrate WebQA Agent using a pinned upstream release/commit.
- [ ] Route WebQA model calls through LiteLLM with a dedicated virtual key.
- [ ] Decide whether WebQA native MCP is exposed through a maintained stdio-to-HTTP bridge or use its authenticated API.
- [ ] Add worker resource limits and per-job isolation.
- [ ] Add English dashboard localization or an English control-plane frontend.

## Phase 3 — visual regression

- [ ] Integrate Syngrisi and its supported database/storage topology.
- [ ] Add baseline approval and visual-diff workflow.
- [ ] Connect Playwright test artifacts to Syngrisi.

## Phase 4 — production hardening

- [ ] Replace Basic Auth bootstrap with OAuth/OIDC and per-client identities.
- [ ] Add browser egress allowlisting and SSRF controls.
- [ ] Add backup/restore automation and retention policies.
- [ ] Add monitoring, alerting, and security scanning.
- [ ] Add end-to-end smoke tests and documented upgrade procedures.
