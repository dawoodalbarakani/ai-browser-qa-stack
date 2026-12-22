#!/usr/bin/env bash
set -Eeuo pipefail
umask 077

if [[ "${CONFIRM_RESTORE:-}" != "YES" ]]; then
  echo "Restore is destructive. Set CONFIRM_RESTORE=YES after reviewing the backup." >&2
  exit 2
fi
if [[ $# -ne 1 || ! -d "$1" ]]; then
  echo "Usage: CONFIRM_RESTORE=YES $0 /absolute/path/to/backup-directory" >&2
  exit 2
fi
BACKUP_DIR="$(cd "$1" && pwd)"
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"
COMPOSE_FILES=("${COMPOSE_FILES:--f compose.yaml -f compose.webqa.yaml}")
read -r -a COMPOSE_ARGS <<< "${COMPOSE_FILES[0]}"
compose() { docker compose "${COMPOSE_ARGS[@]}" "$@"; }

(
  cd "$BACKUP_DIR"
  sha256sum --check SHA256SUMS
)
for file in webqa-postgres.dump syngrisi-mongodb.archive.gz syngrisi-images.tar.gz syngrisi-backups.tar.gz webqa-shared.tar.gz; do
  [[ -s "$BACKUP_DIR/$file" ]] || { echo "Missing or empty backup file: $file" >&2; exit 1; }
done

echo "Stopping application writers..."
compose stop webqa-be webqa-mcp syngrisi
echo "Restoring PostgreSQL..."
compose exec -T webqa-db sh -c 'pg_restore --clean --if-exists --no-owner -U "$POSTGRES_USER" -d "$POSTGRES_DB"' < "$BACKUP_DIR/webqa-postgres.dump"
echo "Restoring MongoDB..."
compose exec -T syngrisi-db mongorestore --drop --gzip --archive < "$BACKUP_DIR/syngrisi-mongodb.archive.gz"

CONFIG="$(compose config --format json)"
volume_name() {
  python3 -c 'import json,sys; d=json.load(sys.stdin); print(d["volumes"][sys.argv[1]]["name"])' "$1" <<< "$CONFIG"
}
restore_volume() {
  local logical="$1" volume="$2"
  docker run --rm -v "$volume:/target" -v "$BACKUP_DIR:/backup:ro" alpine:3.21 \
    sh -c "find /target -mindepth 1 -maxdepth 1 -exec rm -rf -- {} + && tar -xzf '/backup/$logical.tar.gz' -C /target"
}
restore_volume syngrisi-images "$(volume_name syngrisi_images)"
restore_volume syngrisi-backups "$(volume_name syngrisi_backups)"
restore_volume webqa-shared "$(volume_name webqa_shared)"

echo "Starting application services..."
compose up -d
echo "Restore completed. Verify health checks and perform an application-level smoke test."
