#!/bin/bash

LOG=${1:-case/logs/firewall.log}
FOUND=""

while IFS= read -r INDICATOR; do
    if grep -qwF "$INDICATOR" "$LOG"; then
        echo "First match in $LOG: $INDICATOR — stopping search."
        FOUND="$INDICATOR"
        break
    fi
done < intel/iocs.txt

if [ -z "$FOUND" ]; then
    echo "No indicator from intel/iocs.txt matched $LOG."
fi

echo "Search finished."
