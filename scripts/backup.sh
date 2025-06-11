#!/bin/bash

TIMESTAMP=$(date +"%Y%m%d_%H%M%S")
BACKUP_DIR="backups/$TIMESTAMP"
mkdir -p "$BACKUP_DIR"

echo " Backing up volumes to $BACKUP_DIR..."

docker run --rm \
  -v model-backend:/volume \
  -v "$PWD/$BACKUP_DIR":/backup \
  alpine \
  sh -c "cd /volume && tar czf /backup/model-backend.tar.gz ."

docker run --rm \
  -v web-backend:/volume \
  -v "$PWD/$BACKUP_DIR":/backup \
  alpine \
  sh -c "cd /volume && tar czf /backup/web-backend.tar.gz ."

echo " Backup complete: $BACKUP_DIR"