#!/bin/bash

# Backup Script for SparkyFitness DB
# Add to cron: 0 3 * * * /path/to/backup.sh

BACKUP_DIR="./backups"
TIMESTAMP=$(date +"%Y%m%d_%H%M%S")
FILENAME="sparky_db_$TIMESTAMP.sql.gz"

mkdir -p $BACKUP_DIR

echo "📦 Backing up Database..."
docker-compose exec -t db pg_dump -U sparky sparkyfitness_db | gzip > "$BACKUP_DIR/$FILENAME"

echo "✅ Backup saved to $BACKUP_DIR/$FILENAME"

# Optional: Delete backups older than 7 days
find $BACKUP_DIR -type f -name "*.sql.gz" -mtime +7 -delete
