#!/bin/bash

./check_ip.sh case/logs/firewall.log "$1" > /dev/null
RESULT=$?

if [ "$RESULT" -eq 0 ]; then
    echo "Decision: $1 is known to the firewall — check what action was taken."
    grep -wF "$1" case/logs/firewall.log | while read -r ACTION SRC ARROW DST; do
        echo "  Firewall: $ACTION -> $DST"
    done
elif [ "$RESULT" -eq 3 ]; then
    echo "Decision: the firewall never saw $1."
else
    echo "Decision: could not complete the check (exit code $RESULT)."
fi
