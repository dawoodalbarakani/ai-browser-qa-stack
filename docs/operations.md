# Operations and troubleshooting

## Service health

The Compose stack exposes Docker health states for the services with stable local probes:

- `litellm`: LiteLLM `/health/liveliness` endpoint.
- `syngrisi`: HTTP response from the local application listener.
- `syngrisi-db`: MongoDB ping.
- `webqa-db` and `webqa-redis`: native readiness probes.
- `webqa-be`: backend `/health` endpoint.
- `dashboard`: Nginx health proxy (see dashboard Nginx configuration).

Playwright MCP and Caddy are intentionally not assigned speculative HTTP health probes; verify their endpoints through the MCP client and external HTTPS route.

## Routine checks

Run from the repository root:

```bash
docker compose -f compose.yaml -f compose.webqa.yaml ps
docker compose -f compose.yaml -f compose.webqa.yaml logs --since=15m --tail=200
docker stats --no-stream
docker system df
```

Inspect one service:

```bash
docker compose -f compose.yaml -f compose.webqa.yaml logs --follow webqa-be
docker inspect --format '{{json .State.Health}}' "$(docker compose -f compose.yaml -f compose.webqa.yaml ps -q webqa-be)"
```

For remote MCP, test the configured endpoint with a real MCP client after authenticating through Caddy. A successful TCP connection alone does not prove the MCP initialize and tool-call flow works.

## Resource limits

Compose applies explicit CPU, memory, and process ceilings to browser automation, LiteLLM, Syngrisi, and MongoDB. These are starting defaults, not capacity guarantees. Adjust them to the host size and expected concurrency; leave headroom for the Docker daemon, database cache, and operating system.

WebQA has separate limits and worker settings in `.env`. Increase concurrency only after measuring memory and CPU under representative test workloads. Browser sessions can be memory-intensive.

## Logs and disk

- Docker JSON logs are rotated on selected services; inspect the effective logging configuration before enabling verbose application logs.
- Monitor free disk space for Docker images, MongoDB, PostgreSQL, screenshots, visual baselines, and WebQA artifacts.
- Set storage alerts on the host. Docker volume growth is not bounded by container memory limits.
- Avoid logging authorization headers, cookies, API keys, or full page content.

## Upgrade and recovery

1. Review upstream release notes and pin image tags/digests and source commits.
2. Create a backup using [backup and restore](backup-restore.md).
3. Deploy to a staging host and run browser, MCP, and visual-regression smoke tests.
4. Promote the tested versions and keep the previous image references for rollback.
5. After upgrades, verify health states, MCP initialization, a small test execution, and visual baseline reads.

Do not treat green container health as proof of end-to-end application correctness. Schedule periodic restore drills and test the complete MCP request path from an external client.
