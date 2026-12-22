# WebQA Agent backend running in local/subprocess mode.
# Source is fetched at a pinned upstream commit; no Docker socket is mounted.
FROM mcr.microsoft.com/playwright/python:v1.58.0-noble

ARG WEBQA_COMMIT=aa156d4ab8b2a4658b13eb33073c686be843d3e4
ENV PYTHONUNBUFFERED=1 \
    PYTHONPATH=/opt/webqa:/opt/webqa/backend \
    PLAYWRIGHT_BROWSERS_PATH=/ms-playwright \
    HOME=/home/pwuser

RUN apt-get update && apt-get install -y --no-install-recommends \
      ca-certificates curl git gnupg \
    && mkdir -p /etc/apt/keyrings \
    && curl -fsSL https://deb.nodesource.com/gpgkey/nodesource-repo.gpg.key \
      | gpg --dearmor -o /etc/apt/keyrings/nodesource.gpg \
    && echo "deb [signed-by=/etc/apt/keyrings/nodesource.gpg] https://deb.nodesource.com/node_20.x nodistro main" \
      > /etc/apt/sources.list.d/nodesource.list \
    && apt-get update && apt-get install -y --no-install-recommends nodejs \
    && rm -rf /var/lib/apt/lists/*

RUN git clone https://github.com/MigoXLab/webqa-agent.git /opt/webqa \
    && git -C /opt/webqa checkout "${WEBQA_COMMIT}" \
    && test "$(git -C /opt/webqa rev-parse HEAD)" = "${WEBQA_COMMIT}"

WORKDIR /opt/webqa

RUN pip install --no-cache-dir --default-timeout=300 \
      -r backend/requirements.txt \
      -r webqa_agent/requirements.txt \
    && npm --prefix webqa_agent install --omit=dev \
    && playwright install chromium \
    && mkdir -p /shared /home/pwuser/.cache /home/pwuser/.config \
    && chown -R pwuser:pwuser /opt/webqa /shared /home/pwuser

USER pwuser

EXPOSE 8000
CMD ["uvicorn", "backend.app.main:app", "--host", "0.0.0.0", "--port", "8000"]
