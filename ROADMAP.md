# Roadmap

## Phase 1 — foundation

- [x] Public repository and Apache-2.0 license metadata.
- [x] Docker Compose foundation for Caddy, remote Playwright MCP, and LiteLLM.
- [x] Multi-provider routing examples.
- [x] Remote MCP client example and security/deployment documentation.
- [ ] Validate selected upstream image tags and MCP transport on a clean Docker host.
- [ ] Add automated Compose and Caddy configuration validation.

## Phase 2 — visual regression (integration added; runtime validation pending)

- [x] Add Syngrisi application and MongoDB services to Compose.
- [x] Add persistent image, backup, and database volumes.
- [x] Add HTTPS reverse proxy route for Syngrisi.
- [x] Document Playwright SDK integration and baseline review workflow.
- [ ] Pin and validate a specific Syngrisi npm release on a Docker host.
- [ ] Add backup/restore automation and visual smoke tests.

## Phase 3 — AI test orchestration

- [ ] Integrate WebQA Agent using a pinned upstream release/commit.
- [ ] Route WebQA model calls through LiteLLM with a dedicated virtual key.
- [ ] Design safe job isolation before granting any service Docker socket access.
- [ ] Decide whether WebQA native MCP is exposed through a maintained stdio-to-HTTP bridge or its authenticated API.
- [ ] Add worker resource limits and per-job isolation.
- [ ] Add English dashboard localization or an English control-plane frontend.

## Phase 4 — production hardening

- [ ] Replace Basic Auth bootstrap with OAuth/OIDC and per-client identities.
- [ ] Add browser egress allowlisting and SSRF controls.
- [ ] Add backup/restore automation and retention policies.
- [ ] Add monitoring, alerting, and security scanning.
- [ ] Add end-to-end smoke tests and documented upgrade procedures.
