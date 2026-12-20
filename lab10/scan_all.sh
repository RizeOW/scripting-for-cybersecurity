#!/bin/bash

# scan_all.sh - check every log in the collection against intel/iocs.txt
# Exit code: 0 = no indicator matched anywhere, 1 = at least one match

IOC_FILE="intel/iocs.txt"
MAX_MATCHES=3
TOTAL_MATCHES=0
LOGS_SCANNED=0

while IFS= read -r -d '' LOGFILE; do
    LOGS_SCANNED=$((LOGS_SCANNED + 1))
    MATCHES=0
    STOPPED_EARLY=0

    while IFS= read -r INDICATOR || [ -n "$INDICATOR" ]; do
        [ -z "$INDICATOR" ] && continue
        if grep -qwF "$INDICATOR" "$LOGFILE"; then
            MATCHES=$((MATCHES + 1))
            if [ "$MATCHES" -ge "$MAX_MATCHES" ]; then
                STOPPED_EARLY=1
                break
            fi
        fi
    done < "$IOC_FILE"

    LINES=$(wc -l < "$LOGFILE")
    FAILED=$(grep -c "Failed password" "$LOGFILE" || true)

    echo "File          : $LOGFILE"
    echo "  Lines       : $LINES"
    echo "  Failed login: $FAILED"
    echo "  IOC matches : $MATCHES"
    if [ "$STOPPED_EARLY" -eq 1 ]; then
        echo "  Note        : stopped checking after $MAX_MATCHES matches"
    fi

    TOTAL_MATCHES=$((TOTAL_MATCHES + MATCHES))
done < <(find case -type f -name "*.log" -print0)

echo ""
echo "Logs scanned        : $LOGS_SCANNED"
echo "Total IOC matches   : $TOTAL_MATCHES"

if [ "$TOTAL_MATCHES" -eq 0 ]; then
    echo "Result: no indicators found - collection looks clean"
    exit 0
else
    echo "Result: indicators found - collection needs further investigation"
    exit 1
fi
