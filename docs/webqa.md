# WebQA Agent integration

The optional WebQA layer is defined in `compose.webqa.yaml`. It is built from a pinned upstream WebQA Agent commit and connects to the existing LiteLLM gateway.

## Why this deployment mode

The upstream Docker Compose deployment mounts the Docker socket into the WebQA backend so it can create agent containers on demand. Access to a Docker socket is effectively host-level administrative access. This project does **not** mount the host Docker socket.

Instead, the backend image includes the WebQA agent runtime and uses WebQA's documented `EXECUTION_MODE=local` subprocess mode. The backend container is isolated from the host, drops Linux capabilities, and has CPU, memory, and process limits. This is a single-host trusted-team mode, not a strong multi-tenant sandbox: an agent process shares the backend container's security boundary. Do not expose WebQA to untrusted users or arbitrary public jobs.

## Enable

1. Set the required values in `.env`: `WEBQA_DOMAIN`, `WEBQA_MCP_DOMAIN`, `DASHBOARD_DOMAIN`, `OPS_USER`, `OPS_PASSWORD_HASH`, `WEBQA_DB_PASSWORD`, `LITELLM_MASTER_KEY`, and provider keys.
2. Start LiteLLM before generating its restricted WebQA key:

```bash
docker compose up -d litellm
```

3. Generate a WebQA-specific LiteLLM virtual key from inside the Compose network (no LiteLLM port is published on the host):

```bash
docker compose run --rm --no-deps --entrypoint python litellm -c 'import json,os,urllib.request; body=json.dumps({"models":["qa-openai","qa-anthropic","qa-gemini"],"metadata":{"purpose":"webqa-agent"}}).encode(); req=urllib.request.Request("http://litellm:4000/key/generate",data=body,headers={"Authorization":"Bearer "+os.environ["LITELLM_MASTER_KEY"],"Content-Type":"application/json"}); print(json.load(urllib.request.urlopen(req))["key"])'
```

Store the returned key as `WEBQA_LLM_API_KEY`; never use the LiteLLM master key as the WebQA application key. If you configured only one provider, also narrow `WEBQA_LLM_AVAILABLE_MODELS` and `WEBQA_LLM_GEN_MODELS` to the aliases you actually enabled, and set the default model accordingly.

4. Generate the Caddy operator password hash:

```bash
docker run --rm caddy:2-alpine caddy hash-password --plaintext 'YOUR_LONG_OPERATOR_PASSWORD'
```

Set the resulting hash as `OPS_PASSWORD_HASH`.

5. Validate and start the complete stack:

```bash
docker compose -f compose.yaml -f compose.webqa.yaml config --quiet
docker compose -f compose.yaml -f compose.webqa.yaml build syngrisi webqa-be webqa-fe dashboard
docker compose -f compose.yaml -f compose.webqa.yaml up -d
docker compose -f compose.yaml -f compose.webqa.yaml ps
```

The backend build downloads WebQA Agent at the pinned `WEBQA_COMMIT`, installs backend and agent dependencies sequentially (the upstream dependency sets have different Pydantic minimums), installs Chromium and Nuclei, and installs the optional Chrome DevTools MCP package. The frontend is built from the same pinned upstream commit. PostgreSQL initializes from the pinned upstream `webqa/init.sql` schema on first volume creation; existing volumes are not reinitialized.

## Remote WebQA MCP

The upstream WebQA Agent includes an official MCP server with Streamable HTTP support. This project packages it in the same pinned backend image and exposes it through a separate Caddy hostname with operator Basic Auth.

1. Start the full platform without the `webqa-mcp` profile.
2. Sign in to WebQA and create an API key under **API Keys**.
3. Put the key in `WEBQA_API_KEY` in `.env`.
4. Start the MCP profile:

```bash
docker compose -f compose.yaml -f compose.webqa.yaml --profile webqa-mcp up -d webqa-mcp
```

The endpoint is `https://<WEBQA_MCP_DOMAIN>/mcp`. It uses Caddy Basic Auth at the edge and the WebQA API key for backend authorization. The API key is separate from the LiteLLM virtual key. Example client settings are in [mcp/client-config.example.json](../mcp/client-config.example.json).

Available tools include `run_test`, `get_test_status`, `get_test_report`, `cancel_test`, `list_businesses`, `list_environments`, and business-file management. The `run_test` report language supports `en-US`.

For remote file uploads, place files in the host directory `webqa/uploads/`; it is mounted read-only at `/uploads` inside the MCP service. Call `upload_business_file` with a path such as `/uploads/sample.png`. This avoids pretending the remote MCP container can read paths from the MCP client's workstation.

## URLs

- English operator dashboard: `https://<DASHBOARD_DOMAIN>`
- WebQA Agent: `https://<WEBQA_DOMAIN>`
- Syngrisi: `https://<SYNGRISI_DOMAIN>`
- Remote Playwright MCP: `https://<MCP_DOMAIN>/mcp`
- Remote WebQA MCP (optional profile): `https://<WEBQA_MCP_DOMAIN>/mcp`

The operator dashboard is English and links to each application. The upstream WebQA product UI is not fully localized by this integration and may still display upstream Chinese-language labels. Do not mistake the English operator landing page for a complete translation of the WebQA application.

## Model configuration

WebQA uses LiteLLM's OpenAI-compatible endpoint `http://litellm:4000/v1`. Configure its model list with the aliases from `litellm/config.yaml`. Create a restricted virtual key allowing only the aliases WebQA needs.

## Operations

```bash
docker compose -f compose.yaml -f compose.webqa.yaml logs -f webqa-be webqa-fe webqa-db webqa-redis
docker compose -f compose.yaml -f compose.webqa.yaml restart webqa-be
docker compose -f compose.yaml -f compose.webqa.yaml down
```

The data volumes `webqa_postgres`, `webqa_redis`, and `webqa_shared` persist across restarts. Do not use `down -v` unless deleting all WebQA data is intentional.

## Upgrade

Change `WEBQA_COMMIT` to a reviewed upstream commit SHA, rebuild the backend and frontend images, and test database migrations and existing test projects before production rollout.
