#!/usr/bin/env bash
set -u

SOURCE_DIR="${1:-input}"
OUTPUT_DIR="${2:-output_sh}"
BACKUP_DIR="$OUTPUT_DIR/backup"
LOG_DIR="$BACKUP_DIR/logs"
TEXT_DIR="$BACKUP_DIR/text"
DATA_DIR="$BACKUP_DIR/data" # Самостійна модифікація: папка для .csv
ARCHIVE_DIR="$OUTPUT_DIR/archive"
LOG_FILE="$OUTPUT_DIR/automation.log"

log_message() {
    local message="$1"
    printf '%s %s\n' "$(date +'%Y-%m-%d %H:%M:%S')" "$message" | tee -a "$LOG_FILE"
}

mkdir -p "$LOG_DIR" "$TEXT_DIR" "$DATA_DIR" "$ARCHIVE_DIR"
touch "$LOG_FILE"

if [[ ! -d "$SOURCE_DIR" ]]; then
    log_message "ERROR Source directory does not exist: $SOURCE_DIR"
    exit 1
fi

count=0
while IFS= read -r -d '' file; do
    extension="${file##*.}"
    extension="$(printf '%s' "$extension" | tr '[:upper:]' '[:lower:]')"
    case "$extension" in
        log)
            destination="$LOG_DIR"
            ;;
        txt)
            destination="$TEXT_DIR"
            ;;
        csv) # Самостійна модифікація: гілка csv
            destination="$DATA_DIR"
            ;;
        *)
            continue
            ;;
    esac

    if cp "$file" "$destination/"; then
        log_message "COPIED $(basename "$file") -> $destination"
        count=$((count + 1))
    else
        log_message "ERROR Cannot copy: $file"
        exit 2
    fi
done < <(find "$SOURCE_DIR" -maxdepth 1 -type f -print0)

timestamp="$(date +'%Y%m%d_%H%M%S')"
archive="$ARCHIVE_DIR/backup_${timestamp}.tar.gz"

if tar -czf "$archive" -C "$OUTPUT_DIR" backup; then
    log_message "ARCHIVE $archive"
else
    log_message "ERROR Cannot create archive"
    exit 3
fi

log_message "DONE Files copied: $count"
exit 0