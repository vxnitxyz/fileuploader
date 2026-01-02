#!/bin/bash

# Nextcloud Restore Script
# This script restores Nextcloud from a backup
# Usage: ./restore.sh [backup-file-path]

set -e

if [ -z "$1" ]; then
    echo "Usage: $0 <backup-file.tar.gz>"
    exit 1
fi

BACKUP_FILE="$1"

if [ ! -f "$BACKUP_FILE" ]; then
    echo "Error: Backup file not found: $BACKUP_FILE"
    exit 1
fi

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

echo -e "${YELLOW}WARNING: This will restore Nextcloud from backup and may overwrite existing data.${NC}"
read -p "Are you sure you want to continue? (yes/no): " confirm

if [ "$confirm" != "yes" ]; then
    echo "Restore cancelled."
    exit 0
fi

echo -e "${GREEN}Stopping Nextcloud services...${NC}"
docker-compose down

# Extract backup
TEMP_DIR=$(mktemp -d)
echo -e "${YELLOW}Extracting backup...${NC}"
tar xzf "$BACKUP_FILE" -C "$TEMP_DIR"
BACKUP_NAME=$(basename "$BACKUP_FILE" .tar.gz)

# Restore Nextcloud files
echo -e "${YELLOW}Restoring Nextcloud files...${NC}"
docker volume create nextcloud_files 2>/dev/null || true
docker run --rm \
  -v nextcloud_files:/var/www/html/data \
  -v "${TEMP_DIR}/${BACKUP_NAME}:/backup" \
  alpine sh -c "cd /var/www/html && rm -rf data/* && tar xzf /backup/nextcloud_files.tar.gz"

# Restore PostgreSQL database
echo -e "${YELLOW}Restoring PostgreSQL database...${NC}"
docker-compose up -d postgres
sleep 5  # Wait for PostgreSQL to start
gunzip < "${TEMP_DIR}/${BACKUP_NAME}/database.sql.gz" | docker exec -i nextcloud-postgres psql -U nextcloud nextcloud

# Start all services
echo -e "${YELLOW}Starting Nextcloud services...${NC}"
docker-compose up -d

# Cleanup
rm -rf "$TEMP_DIR"

echo -e "${GREEN}✓ Restore completed successfully!${NC}"
echo -e "Nextcloud should be accessible now. Wait a minute for services to fully start."

