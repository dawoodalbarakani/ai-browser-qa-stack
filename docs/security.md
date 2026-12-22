# Security baseline

## Secrets

- Keep all secrets in an untracked `.env` file for local bootstrap only.
- For production, use Docker secrets or an external secret manager and adapt service configuration to consume mounted secret files.
- Use separate credentials for MCP clients, LiteLLM, Syngrisi, CI, and test accounts.
- Rotate credentials and revoke unused client identities.

## Remote MCP

- Expose only Caddy on ports 80/443.
- Keep Playwright MCP on the internal `mcp_private` network.
- Caddy applies HTTP Basic Auth before proxying requests. Use a long unique password and TLS.
- Consider OAuth/OIDC and per-client authorization before multi-tenant use.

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
- Never run tests with production administrator credentials.

## Container hardening

- Keep Docker socket access out of the browser container.
- Keep databases and model endpoints unexposed.
- Pin images by immutable digest for production.
- Apply CPU/memory limits, image scanning, and host patching.
- Review browser container capabilities and run as a non-root user where supported.
