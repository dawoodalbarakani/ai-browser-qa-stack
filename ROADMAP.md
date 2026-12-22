# Roadmap

## Phase 1 — foundation

- [x] Public repository and Apache-2.0 license metadata.
- [x] Docker Compose foundation for Caddy, remote Playwright MCP, and LiteLLM.
- [x] Multi-provider routing examples.
- [x] Remote MCP client example and security/deployment documentation.
- [ ] Validate all image tags, MCP transport, and Caddy configuration on a clean Docker host.

## Phase 2 — visual regression

- [x] Add Syngrisi application and MongoDB services to Compose.
- [x] Add persistent image, backup, and database volumes.
- [x] Add HTTPS reverse proxy route for Syngrisi.
- [x] Document Playwright SDK integration and baseline review workflow.
- [ ] Pin and validate a specific Syngrisi npm release on a Docker host.
- [ ] Add backup/restore automation and visual smoke tests.

## Phase 3 — AI orchestration and operator console

- [x] Add pinned WebQA Agent backend and frontend deployment overlay.
- [x] Route WebQA model calls through LiteLLM's OpenAI-compatible API.
- [x] Document restricted LiteLLM virtual key setup.
- [x] Avoid host Docker socket access; run local subprocess mode in a restricted backend container.
- [x] Add English operator dashboard with service health checks and links.
- [ ] Validate WebQA migrations, agent execution, and provider calls on a Docker host.
- [ ] Fully localize the upstream WebQA application UI or replace it with an English-first fork.

## Phase 4 — production hardening

- [ ] Replace Basic Auth bootstrap with OAuth/OIDC and per-client identities.
- [ ] Add browser egress allowlisting and SSRF controls.
- [ ] Move WebQA execution to isolated Kubernetes Jobs or dedicated sandbox workers for multi-tenant deployments.
- [ ] Add backup/restore automation and retention policies.
- [ ] Add monitoring, alerting, and security scanning.
- [ ] Add end-to-end smoke tests and documented upgrade procedures.
