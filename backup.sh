#!/bin/sh
# Hot backup: the stack keeps running.
# Produces backups/<timestamp>.tar.gz containing:
#   - db.sql        : pg_dumpall of the whole Postgres cluster (consistent snapshot)
#   - data/forgejo/ : Forgejo data (repositories, attachments, config...)
#   - .env          : secrets needed to restore
set -eu

cd "$(dirname "$0")"
umask 077
mkdir -p backups

TIMESTAMP=$(date +"%Y%m%d%H%M%S")
BACKUP_FILE="backups/$TIMESTAMP.tar.gz"
TMP_DIR=$(mktemp -d)
trap 'rm -rf "$TMP_DIR"' EXIT

# Database: pg_dumpall gives a consistent snapshot without stopping Postgres.
podman-compose -f docker-compose.yml exec -T postgres \
    sh -c 'pg_dumpall -U "$POSTGRES_USER"' > "$TMP_DIR/db.sql"
[ -s "$TMP_DIR/db.sql" ] || { echo "Database dump is empty" >&2; exit 1; }

cp .env "$TMP_DIR/.env" 2>/dev/null || echo "Warning: no .env found, not included" >&2

# Forgejo files are owned by subuids, hence `podman unshare`.
# tar exit code 1 = "file changed as we read it" (expected on a live system).
podman unshare tar -czf "$BACKUP_FILE" \
    --warning=no-file-changed \
    data/forgejo \
    -C "$TMP_DIR" db.sql $( [ -f "$TMP_DIR/.env" ] && echo .env ) \
    || [ $? -eq 1 ]

echo "Backup created at $BACKUP_FILE"
