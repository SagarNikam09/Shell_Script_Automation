# Log Analytics & Backup Automation

This project automates log parsing, reporting, and archiving using Bash.

## Features
- Parses web access logs to generate analytics (CSV, TXT, JSON)
- Compresses daily logs into `.tar.gz`
- Generates and verifies SHA256 checksums
- Automatically deletes archives older than 7 days
- Runs daily via cron
- Supports optional email notification

## Scripts
1. log_report.sh — Parses logs and generates reports
2. verify_archive.sh — Verifies checksums
3. run_daily.sh — Orchestrates daily automation

## Setup
```
mkdir -p ~/loglab/raw ~/loglab/archive ~/loglab/reports
chmod +x ~/loglab/*.sh
```

## Schedule
```
crontab -e
0 2 * * * bash ~/loglab/run_daily.sh >> ~/loglab/cron.log 2>&1
```
