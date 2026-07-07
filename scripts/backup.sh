#!/bin/bash
set -e
BACKUP_DIR="./storage/backups/$(date +%Y-%m-%d)"
mkdir -p "$BACKUP_DIR"

echo "Backup iniciado em $(date)"
docker compose exec -T postgres_master pg_dump -U bovicontrol bovicontrol_master > "$BACKUP_DIR/master_$(date +%H%M).sql"

echo "Backup concluído: $BACKUP_DIR"
ls -lh "$BACKUP_DIR"
