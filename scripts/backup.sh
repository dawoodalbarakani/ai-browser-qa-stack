#!/usr/bin/env bash
set -Eeuo pipefail
umask 077

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"
BACKUP_DIR="${BACKUP_DIR:-$ROOT/backups}"
RETENTION_DAYS="${BACKUP_RETENTION_DAYS:-14}"
COMPOSE_FILES=("${COMPOSE_FILES:--f compose.yaml -f compose.webqa.yaml}")
read -r -a COMPOSE_ARGS <<< "${COMPOSE_FILES[0]}"
compose() { docker compose "${COMPOSE_ARGS[@]}" "$@"; }

mkdir -p "$BACKUP_DIR"
chmod 700 "$BACKUP_DIR"
STAMP="$(date -u +%Y%m%dT%H%M%SZ)"
DEST="$BACKUP_DIR/$STAMP"
mkdir -m 700 "$DEST"
cleanup() { rm -rf "$DEST"; }
trap cleanup ERR

echo "Creating backup in $DEST"
compose exec -T webqa-db sh -c 'pg_dump -U "$POSTGRES_USER" -d "$POSTGRES_DB" -Fc' > "$DEST/webqa-postgres.dump"
compose exec -T syngrisi-db mongodump --db SyngrisiDb --archive --gzip > "$DEST/syngrisi-mongodb.archive.gz"

CONFIG="$(compose config --format json)"
volume_name() {
  python3 -c 'import json,sys; d=json.load(sys.stdin); print(d["volumes"][sys.argv[1]]["name"])' "$1" <<< "$CONFIG"
}
archive_volume() {
  local logical="$1" volume="$2"
  docker run --rm -v "$volume:/source:ro" -v "$DEST:/backup" alpine:3.21 \
    sh -c "tar -czf '/backup/$logical.tar.gz' -C /source ."
}
archive_volume syngrisi-images "$(volume_name syngrisi_images)"
archive_volume syngrisi-backups "$(volume_name syngrisi_backups)"
archive_volume webqa-shared "$(volume_name webqa_shared)"

(
  cd "$DEST"
  sha256sum *.dump *.gz > SHA256SUMS
)
printf 'Backup completed: %s\n' "$DEST"
trap - ERR

if [[ "$RETENTION_DAYS" =~ ^[0-9]+$ ]] && (( RETENTION_DAYS > 0 )); then
  find "$BACKUP_DIR" -mindepth 1 -maxdepth 1 -type d -name '20*' -mtime +"$RETENTION_DAYS" -exec rm -rf -- {} +
fi
