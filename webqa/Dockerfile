# WebQA Agent backend running in local/subprocess mode.
# Source is fetched at a pinned upstream commit; no Docker socket is mounted.
FROM mcr.microsoft.com/playwright/python:v1.58.0-noble

ARG WEBQA_COMMIT=aa156d4ab8b2a4658b13eb33073c686be843d3e4
ARG NUCLEI_VERSION=3.3.7
ENV PYTHONUNBUFFERED=1 \
    PYTHONPATH=/opt/webqa:/opt/webqa/backend \
    PLAYWRIGHT_BROWSERS_PATH=/ms-playwright \
    PW_TEST_SCREENSHOT_NO_FONTS_READY=1 \
    PUPPETEER_EXECUTABLE_PATH=/usr/local/bin/chromium-pw \
    HOME=/home/pwuser

RUN apt-get update && apt-get install -y --no-install-recommends \
      ca-certificates curl git gnupg unzip fontconfig libgbm1 \
    && mkdir -p /etc/apt/keyrings \
    && curl -fsSL https://deb.nodesource.com/gpgkey/nodesource-repo.gpg.key \
      | gpg --dearmor -o /etc/apt/keyrings/nodesource.gpg \
    && echo "deb [signed-by=/etc/apt/keyrings/nodesource.gpg] https://deb.nodesource.com/node_20.x nodistro main" \
      > /etc/apt/sources.list.d/nodesource.list \
    && apt-get update && apt-get install -y --no-install-recommends nodejs \
    && arch="$(dpkg --print-architecture)" \
    && curl -fsSL "https://github.com/projectdiscovery/nuclei/releases/download/v${NUCLEI_VERSION}/nuclei_${NUCLEI_VERSION}_linux_${arch}.zip" -o /tmp/nuclei.zip \
    && unzip -q /tmp/nuclei.zip nuclei -d /tmp \
    && install -m 0755 /tmp/nuclei /usr/local/bin/nuclei \
    && rm -f /tmp/nuclei.zip /tmp/nuclei \
    && rm -rf /var/lib/apt/lists/*

RUN git clone https://github.com/MigoXLab/webqa-agent.git /opt/webqa \
    && git -C /opt/webqa checkout "${WEBQA_COMMIT}" \
    && test "$(git -C /opt/webqa rev-parse HEAD)" = "${WEBQA_COMMIT}"

WORKDIR /opt/webqa

# Install sequentially: upstream backend pins pydantic 2.9.2 while the agent
# requirements require pydantic >=2.11.7; the agent dependency set must win.
RUN pip install --no-cache-dir --default-timeout=300 -r backend/requirements.txt \
    && pip install --no-cache-dir --default-timeout=300 -r webqa_agent/requirements.txt \
    && npm --prefix webqa_agent install --omit=dev \
    && npm install --global chrome-devtools-mcp@latest \
    && playwright install chromium \
    && CHROMIUM="$(find /ms-playwright -type f \\( -path '*/chrome-linux/chrome' -o -path '*/chrome-linux64/chrome' \\) 2>/dev/null | head -1)" \
    && test -n "$CHROMIUM" \
    && ln -sf "$CHROMIUM" /usr/local/bin/chromium-pw \
    && /usr/local/bin/chromium-pw --version \
    && mkdir -p /shared /home/pwuser/.cache /home/pwuser/.config \
    && chown -R pwuser:pwuser /opt/webqa /shared /home/pwuser

USER pwuser

RUN nuclei -update-templates -silent

EXPOSE 8000
CMD ["uvicorn", "backend.app.main:app", "--host", "0.0.0.0", "--port", "8000"]
