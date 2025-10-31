#!/bin/bash
# log_report.sh — Parse logs and generate analytics

RAW_LOG=~/loglab/raw/access.log
REPORT_DIR=~/loglab/reports
DATE=$(date +"%Y-%m-%d_%H-%M-%S")

mkdir -p "$REPORT_DIR"

CSV_REPORT="$REPORT_DIR/log_report_$DATE.csv"
TXT_REPORT="$REPORT_DIR/log_summary_$DATE.txt"
JSON_REPORT="$REPORT_DIR/log_report_$DATE.json"

if [[ ! -f "$RAW_LOG" ]]; then
    echo "Error: Log file not found at $RAW_LOG"
    exit 1
fi

echo "IP,Requests" > "$CSV_REPORT"
awk '{print $1}' "$RAW_LOG" | sort | uniq -c | awk '{print $2","$1}' >> "$CSV_REPORT"

TOTAL_REQ=$(wc -l < "$RAW_LOG")
UNIQUE_IP=$(awk '{print $1}' "$RAW_LOG" | sort -u | wc -l)
SUCCESS=$(grep "200" "$RAW_LOG" | wc -l)
REDIRECT=$(grep "302" "$RAW_LOG" | wc -l)
ERRORS=$(grep -E "4[0-9]{2}|5[0-9]{2}" "$RAW_LOG" | wc -l)

cat <<EOF > "$TXT_REPORT"
Log Summary Report — $DATE
==========================
Total Requests: $TOTAL_REQ
Unique IPs: $UNIQUE_IP
Successful (200): $SUCCESS
Redirects (302): $REDIRECT
Errors (4xx/5xx): $ERRORS
EOF

# === Trend Comparison ===
YESTERDAY_REPORT=$(ls -t "$REPORT_DIR"/log_summary_*.txt 2>/dev/null | sed -n 2p)
if [[ -f "$YESTERDAY_REPORT" ]]; then
    Y_TOTAL=$(grep "Total Requests" "$YESTERDAY_REPORT" | awk '{print $3}')
    Y_UNIQUE=$(grep "Unique IPs" "$YESTERDAY_REPORT" | awk '{print $3}')
    Y_ERRORS=$(grep "Errors" "$YESTERDAY_REPORT" | awk '{print $2}')

    change() {
        old=$1; new=$2
        if [[ $old -eq 0 ]]; then echo "N/A"; else
            awk -v o="$old" -v n="$new" 'BEGIN {printf "%.2f%%", ((n - o) / o) * 100}'
        fi
    }

    echo -e "\nTrend Comparison (vs Yesterday):" >> "$TXT_REPORT"
    echo "--------------------------------" >> "$TXT_REPORT"
    echo "Traffic Change: $(change $Y_TOTAL $TOTAL_REQ)" >> "$TXT_REPORT"
    echo "Unique IP Change: $(change $Y_UNIQUE $UNIQUE_IP)" >> "$TXT_REPORT"
    echo "Error Rate Change: $(change $Y_ERRORS $ERRORS)" >> "$TXT_REPORT"
else
    echo "No previous report found — trend comparison skipped." >> "$TXT_REPORT"
fi

# === JSON Report ===
cat <<EOF2 > "$JSON_REPORT"
{
  "date": "$DATE",
  "total_requests": $TOTAL_REQ,
  "unique_ips": $UNIQUE_IP,
  "successful": $SUCCESS,
  "redirects": $REDIRECT,
  "errors": $ERRORS
}
EOF2

echo "Reports generated:"
echo "$CSV_REPORT"
echo "$TXT_REPORT"
echo "$JSON_REPORT"
