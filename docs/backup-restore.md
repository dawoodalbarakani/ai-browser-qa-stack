# Backup and restore

The backup scripts cover the stateful data in the full Compose deployment:

- WebQA PostgreSQL database (custom-format `pg_dump`).
- Syngrisi MongoDB database (`mongodump` archive).
- Syngrisi baseline images and its backup directory.
- WebQA shared execution artifacts.

Redis is treated as a rebuildable queue/cache and is not included. Caddy certificates/configuration are also not included; Caddy can re-issue certificates after DNS and ports are available.

## Create a backup

Run from the repository root with the full platform running and Docker access:

```bash
chmod +x scripts/backup.sh scripts/restore.sh
./scripts/backup.sh
```

Backups are written to `./backups/<UTC timestamp>/` with restrictive permissions and a SHA-256 manifest. Configure `BACKUP_DIR` to use a mounted disk, and `BACKUP_RETENTION_DAYS` (default 14) to control local retention.

For example, to store backups on a dedicated mounted disk:

```bash
BACKUP_DIR=/srv/qa-backups BACKUP_RETENTION_DAYS=30 ./scripts/backup.sh
```

Copy completed backup directories to an encrypted off-host destination. Local retention is not a substitute for off-site storage. Protect backups as sensitive data: test artifacts may contain credentials, customer data, screenshots, and source code.

## Restore

**Restore is destructive.** It replaces the current WebQA and Syngrisi database contents and overwrites the backed-up persistent directories. First stop scheduled activity and make a separate copy of the current data. Then:

```bash
CONFIRM_RESTORE=YES ./scripts/restore.sh /absolute/path/to/backups/<UTC timestamp>
```

The script verifies checksums, stops application writers, restores the databases and persistent directories, then starts the Compose stack. Review the output and verify WebQA, Syngrisi, the dashboard, and MCP endpoints manually.

## Operational notes

- Run backups on a schedule using the host's systemd timer or cron; the repository does not install a scheduler automatically.
- Keep at least one encrypted off-host copy and periodically test restores on an isolated host.
- Back up before upgrades and retain the previous image tags and Compose configuration alongside the backup.
- The scripts expect the full overlay (`compose.yaml` + `compose.webqa.yaml`) and all relevant services to be running.
- MongoDB and PostgreSQL versions should match the versions used when the backup was created for predictable restores.
