# Contributing

Thanks for helping improve AI Browser QA Stack.

## Development principles

- Keep upstream integrations loosely coupled and version-pinned.
- Never commit secrets, real credentials, browser profiles, or private test artifacts.
- Prefer small changes with a clear validation command.
- Document security implications for changes that affect MCP, browser egress, or Docker privileges.

## Local validation

```bash
cp .env.example .env
# Replace example placeholders before starting services.
docker compose config --quiet
```

For runtime changes, include the relevant service logs and reproduction steps in the pull request. Do not include secrets in logs or screenshots.
