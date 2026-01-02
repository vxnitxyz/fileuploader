#!/bin/bash

# Nextcloud Backup Script
# This script backs up Nextcloud data, database, and configuration
# Usage: ./backup.sh [backup-destination-path]

set -e

# Configuration
BACKUP_DIR="${1:-./backups}"
TIMESTAMP=$(date +%Y%m%d_%H%M%S)
BACKUP_NAME="nextcloud_backup_${TIMESTAMP}"
BACKUP_PATH="${BACKUP_DIR}/${BACKUP_NAME}"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo -e "${GREEN}Starting Nextcloud backup...${NC}"

# Create backup directory
mkdir -p "${BACKUP_PATH}"

# Backup Nextcloud files
echo -e "${YELLOW}Backing up Nextcloud files...${NC}"
docker run --rm \
  --volumes-from nextcloud-app \
  -v "${BACKUP_PATH}:/backup" \
  alpine tar czf /backup/nextcloud_files.tar.gz -C /var/www/html data

# Backup PostgreSQL database
echo -e "${YELLOW}Backing up PostgreSQL database...${NC}"
docker exec nextcloud-postgres pg_dump -U nextcloud nextcloud | gzip > "${BACKUP_PATH}/database.sql.gz"

# Backup Redis data (optional, usually not critical)
echo -e "${YELLOW}Backing up Redis data...${NC}"
docker exec nextcloud-redis redis-cli --rdb - > "${BACKUP_PATH}/redis.rdb" 2>/dev/null || echo "Redis backup skipped (optional)"

# Create backup info file
cat > "${BACKUP_PATH}/backup_info.txt" << EOF
Nextcloud Backup Information
============================
Date: $(date)
Backup Name: ${BACKUP_NAME}
Docker Compose Version: $(docker-compose version --short 2>/dev/null || echo "N/A")

Contents:
- nextcloud_files.tar.gz: All Nextcloud data files
- database.sql.gz: PostgreSQL database dump
- redis.rdb: Redis data dump (optional)

To restore:
1. Stop Nextcloud: docker-compose down
2. Restore files: docker run --rm -v nextcloud_files:/var/www/html/data -v \$(pwd)/${BACKUP_NAME}:/backup alpine tar xzf /backup/nextcloud_files.tar.gz -C /var/www/html
3. Restore database: gunzip < ${BACKUP_NAME}/database.sql.gz | docker exec -i nextcloud-postgres psql -U nextcloud nextcloud
4. Start Nextcloud: docker-compose up -d
EOF

# Compress entire backup
echo -e "${YELLOW}Compressing backup...${NC}"
cd "${BACKUP_DIR}"
tar czf "${BACKUP_NAME}.tar.gz" "${BACKUP_NAME}"
rm -rf "${BACKUP_NAME}"

BACKUP_SIZE=$(du -h "${BACKUP_NAME}.tar.gz" | cut -f1)
echo -e "${GREEN}✓ Backup completed successfully!${NC}"
echo -e "  Location: ${BACKUP_DIR}/${BACKUP_NAME}.tar.gz"
echo -e "  Size: ${BACKUP_SIZE}"

# Optional: Clean up old backups (keep last 7 days)
echo -e "${YELLOW}Cleaning up old backups (keeping last 7 days)...${NC}"
find "${BACKUP_DIR}" -name "nextcloud_backup_*.tar.gz" -type f -mtime +7 -delete

echo -e "${GREEN}Done!${NC}"

