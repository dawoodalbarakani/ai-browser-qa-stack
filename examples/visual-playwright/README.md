# Playwright + Syngrisi visual example

This example sends Playwright screenshots to the self-hosted Syngrisi service for baseline comparison.

## Setup

```bash
cd examples/visual-playwright
cp .env.example .env
npm install
npx playwright install chromium
```

Edit `.env` and set:
- `BASE_URL`: application URL under test.
- `SYNGRISI_URL`: the deployed Syngrisi HTTPS URL.
- `SYNGRISI_API_KEY`: project API key created in Syngrisi.
- Optional app, branch, and run labels.

## Run

```bash
npm test
```

The test uses `autoAccept: false`. New baselines must be reviewed and accepted in Syngrisi; the example does not silently approve visual changes.

## CI

Store `SYNGRISI_URL`, `SYNGRISI_API_KEY`, and `BASE_URL` as CI secrets/variables. Never commit the real API key. Set `GIT_BRANCH` and `CI_RUN_ID` from the CI provider to group visual runs.
