# Third-party notices

This repository orchestrates upstream projects as containers or packages. It does not vendor their full source trees. The following files or runtime components are derived from or distributed under the upstream projects' terms:

| Component | Use in this repository | Upstream license | Source |
|---|---|---|---|
| WebQA Agent | Pinned backend/frontend build source; `webqa/init.sql` is copied from the pinned source commit | Apache-2.0 | https://github.com/MigoXLab/webqa-agent |
| Microsoft Playwright | Remote Playwright MCP container; `webqa/seccomp_profile.json` is adapted from its Docker seccomp profile | Apache-2.0 | https://github.com/microsoft/playwright |
| Syngrisi | Runtime npm package and Playwright SDK | MIT | https://github.com/syngrisi/syngrisi |
| LiteLLM | Runtime container image and provider gateway | MIT (community edition; enterprise paths may have separate terms) | https://github.com/BerriAI/litellm |
| Caddy | Runtime reverse-proxy container image | Apache-2.0 | https://github.com/caddyserver/caddy |
| Nginx | Runtime dashboard container image | BSD-2-Clause | https://github.com/nginx/nginx |

The Apache-2.0 license text is included in [LICENSE](LICENSE). Syngrisi and LiteLLM are consumed as upstream runtime artifacts; their source code is not copied into this repository. Their respective license and notice files remain part of the upstream packages/images.

The upstream WebQA Agent and Microsoft Playwright license notices apply to the copied SQL bootstrap and seccomp profile respectively. Refer to the pinned upstream repositories for the full corresponding notices and source history.
