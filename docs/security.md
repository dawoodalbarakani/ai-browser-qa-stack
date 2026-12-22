# Security baseline

## Secrets

- Keep all secrets in an untracked `.env` file for local bootstrap only.
- For production, use Docker secrets or an external secret manager and adapt service configuration to consume mounted secret files.
- Use separate credentials for MCP clients, operator access, LiteLLM, WebQA, Syngrisi, CI, and test accounts.
- Never put the LiteLLM master key in the WebQA container. Use a restricted virtual key.
- Rotate credentials and revoke unused client identities.

## Remote MCP and operator UI

- Expose only Caddy on ports 80/443.
- Keep Playwright MCP on the internal `mcp_private` network.
- Caddy applies Basic Auth to the MCP endpoint and to WebQA/operator pages. Use unique strong passwords and TLS.
- Consider OAuth/OIDC and per-client authorization before multi-tenant use.
- The English dashboard's Nginx health proxy is read-only, non-root, drops all Linux capabilities, and exposes only fixed health-check paths; it is attached to private service networks for those probes.

## WebQA execution

- Never mount the host Docker socket into WebQA or the browser.
- WebQA local execution mode runs agent subprocesses inside the backend container. The container drops Linux capabilities, uses Microsoft's Playwright seccomp profile with unprivileged user-namespace support, and has CPU, memory, process, and temporary-storage limits.
- WebQA reaches the model gateway over the internal-only `litellm_private` network; browser traffic uses the separate `browser_egress` network. LiteLLM alone has provider egress through `model_egress`.
- This is not a hostile-code sandbox. Only trusted operators should be allowed to submit jobs. For multi-tenant use, move execution to isolated Kubernetes Jobs or a dedicated sandbox worker pool.
- Keep backend, PostgreSQL, and Redis ports unpublished. Only the WebQA backend joins the database network; the frontend, MCP service, and dashboard health proxy use a separate internal API network.
- Restrict test targets and avoid production administrator credentials.

## Visual testing and database

- Syngrisi authentication is enabled by default. Create individual application credentials in its UI.
- MongoDB has no host-published port and runs on the internal `syngrisi_data` network. Its no-auth mode is acceptable only while that network remains private and contains only trusted services.
- Do not connect untrusted containers to `syngrisi_data`.
- Keep visual baseline auto-accept disabled by default; review and approve new baselines deliberately.
- Protect screenshots and DOM dumps as potentially sensitive data. Scrub tokens, cookies, personal data, and authorization headers.

## Browser isolation and egress

- Use ephemeral browser sessions and separate test identities.
- Restrict allowed test destinations at the host firewall or an explicit egress proxy.
- Block loopback, RFC1918, link-local, cloud metadata, Docker host, and internal control-plane destinations unless allowlisted.
- Treat page content as untrusted. Prompt injection in a tested site must not obtain secrets or invoke privileged tools.

## Container hardening

- Keep Docker socket access out of all application containers.
- Keep databases and model endpoints unexposed.
- Pin images by immutable digest for production.
- Apply CPU/memory limits, image scanning, and host patching.
- Back up persistent data and test restores.
