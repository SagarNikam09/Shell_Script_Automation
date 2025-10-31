#!/bin/bash
# run_daily.sh — Automate report generation, rotation, and archiving

LOG_DIR=~/loglab/raw
ARCHIVE_DIR=~/loglab/archive
REPORT_DIR=~/loglab/reports
DATE=$(date +"%Y-%m-%d")

mkdir -p "$ARCHIVE_DIR"

bash ~/loglab/log_report.sh

tar -czf "$ARCHIVE_DIR/logs_$DATE.tar.gz" -C "$LOG_DIR" .
sha256sum "$ARCHIVE_DIR/logs_$DATE.tar.gz" > "$ARCHIVE_DIR/logs_$DATE.sha256"

find "$ARCHIVE_DIR" -type f -name "*.tar.gz" -mtime +7 -delete
find "$ARCHIVE_DIR" -type f -name "*.sha256" -mtime +7 -delete

# === Optional Email Reporting ===
EMAIL="youremail@example.com"
LATEST_REPORT=$(ls -t ~/loglab/reports/log_summary_*.txt | head -n1)

if [[ -f "$LATEST_REPORT" ]]; then
    if command -v mail &>/dev/null; then
        mail -s "Daily Log Report: $DATE" "$EMAIL" < "$LATEST_REPORT"
        echo "Report emailed to $EMAIL"
    else
        echo "Mail command not found; skipping email."
    fi
fi

echo "Daily rotation complete — $DATE"
