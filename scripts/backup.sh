#!/bin/bash

set -euo pipefail
umask 077

# Backup configuration
SOURCE="/srv/labdata"
DEST="/var/backups/labdata"
LOG="/var/log/lab-backup.log"

TIMESTAMP=$(date +%Y-%m-%d_%H-%M-%S)
ARCHIVE="$DEST/labdata_$TIMESTAMP.tar.gz"

# Logging function
log() {
    echo "$(date '+%Y-%m-%d %H:%M:%S') - $1" >> "$LOG"
}

# Check source directory
if [ ! -d "$SOURCE" ]; then
    log "ERROR: Source directory does not exist"
    exit 1
fi

# Prepare backup directory
mkdir -p "$DEST"
chmod 700 "$DEST"

log "Backup started"

# Create and verify backup
if tar -czf "$ARCHIVE" -C /srv labdata &&
   tar -tzf "$ARCHIVE" > /dev/null; then
    log "SUCCESS: Backup created and verified: $ARCHIVE"
else
    rm -f "$ARCHIVE"
    log "ERROR: Backup failed"
    exit 1
fi
