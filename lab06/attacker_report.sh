#!/bin/bash

# attacker_report.sh - summarise failed SSH logins in a log file
# Usage: ./attacker_report.sh <logfile>

if [ $# -ne 1 ]; then
    echo "Usage: $0 <logfile>" >&2
    exit 1
fi

LOGFILE=$1

if [ ! -f "$LOGFILE" ]; then
    echo "Error: file '$LOGFILE' not found" >&2
    exit 2
fi

FAILED_TOTAL=$(grep -c "Failed password" "$LOGFILE")

TOP_ATTACKER=$(grep "Failed password" "$LOGFILE" |
    awk '{for(i=1;i<=NF;i++) if($i=="from") print $(i+1)}' |
    sort | uniq -c | sort -nr | head -n 1 | awk '{print $2}')

# Reuse top3.sh (it takes an optional log file argument)
TOP3=$(./top3.sh "$LOGFILE" | tail -n +2)

TOP_USERS=$(grep "Failed password" "$LOGFILE" |
    awk '{for(i=1;i<=NF;i++) if($i=="for") print $(i+1)}' |
    sort | uniq -c | sort -nr | head -n 3)

echo "Attacker report for: $LOGFILE"
echo "Failed password events : $FAILED_TOTAL"
echo "Top attacker           : ${TOP_ATTACKER:-none}"
echo ""
echo "Top 3 failed-login sources:"
echo "$TOP3"
echo ""
echo "Top 3 targeted usernames:"
echo "$TOP_USERS"

exit 0
