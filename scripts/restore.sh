#!/bin/bash

if [ -z "$1" ]; then
  echo "Please provide a backup folder timestamp."
  echo "Usage: ./scripts/restore.sh 20250610_191500"
  exit 1
fi

BACKUP_DIR="backups/$1"

if [ ! -d "$BACKUP_DIR" ]; then
  echo "Backup directory $BACKUP_DIR does not exist."
  exit 1
fi

echo "Restoring volumes from $BACKUP_DIR..."

docker run --rm \
  -v model-backend:/volume \
  -v "$PWD/$BACKUP_DIR":/backup \
  alpine \
  sh -c "cd /volume && tar xzf /backup/model-backend.tar.gz"

docker run --rm \
  -v web-backend:/volume \
  -v "$PWD/$BACKUP_DIR":/backup \
  alpine \
  sh -c "cd /volume && tar xzf /backup/web-backend.tar.gz"

echo "Restore complete."