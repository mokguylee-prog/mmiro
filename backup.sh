#!/usr/bin/env bash
set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "$0")" && pwd)"
PROJECT_NAME="$(basename "$PROJECT_DIR")"
TIMESTAMP="$(date +%Y%m%d_%H%M%S)"
BACKUP_DIR="${2:-$HOME/Backups/mmiro}"
ARCHIVE="$BACKUP_DIR/${PROJECT_NAME}_${TIMESTAMP}.tar.gz"

mkdir -p "$BACKUP_DIR"

echo ">>> Backing up $PROJECT_DIR"
echo ">>> Destination: $ARCHIVE"

tar \
  --exclude='.build' \
  --exclude='.git' \
  --exclude='*.o' \
  --exclude='*.d' \
  -czf "$ARCHIVE" \
  -C "$(dirname "$PROJECT_DIR")" \
  "$PROJECT_NAME"

SIZE="$(du -sh "$ARCHIVE" | cut -f1)"
echo ">>> Done ($SIZE)"

# 최근 10개만 보관
KEEP=10
COUNT="$(ls -1 "$BACKUP_DIR"/${PROJECT_NAME}_*.tar.gz 2>/dev/null | wc -l | tr -d ' ')"
if [ "$COUNT" -gt "$KEEP" ]; then
  DELETE=$(( COUNT - KEEP ))
  ls -1t "$BACKUP_DIR"/${PROJECT_NAME}_*.tar.gz | tail -n "$DELETE" | xargs rm -f
  echo ">>> Removed $DELETE old backup(s), keeping latest $KEEP"
fi

echo ">>> Backups in $BACKUP_DIR:"
ls -1t "$BACKUP_DIR"/${PROJECT_NAME}_*.tar.gz 2>/dev/null | head -5
