const checks = [
  { id: 'webqa', url: '/health/webqa' },
  { id: 'syngrisi', url: '/health/syngrisi' },
  { id: 'litellm', url: '/health/litellm' },
];

async function checkService(service) {
  const badge = document.querySelector(`[data-status="${service.id}"]`);
  if (!badge) return;
  badge.textContent = 'Checking';
  badge.className = 'status checking';
  try {
    const response = await fetch(service.url, { cache: 'no-store', redirect: 'manual', signal: AbortSignal.timeout(5000) });
    const isRedirect = response.status >= 300 && response.status < 400;
    if (!response.ok && !isRedirect) throw new Error(`HTTP ${response.status}`);
    badge.textContent = 'Operational';
    badge.className = 'status';
  } catch {
    badge.textContent = 'Unavailable';
    badge.className = 'status down';
  }
}

async function refresh() {
  await Promise.all(checks.map(checkService));
}

document.getElementById('refresh')?.addEventListener('click', refresh);
refresh();
setInterval(refresh, 30000);
