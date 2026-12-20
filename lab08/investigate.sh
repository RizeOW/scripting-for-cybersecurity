#!/bin/bash

# investigate.sh - look up an IP address or a username in a log
# Usage: ./investigate.sh <logfile> <ip_or_username>
# Exit codes: 0 found, 1 usage, 2 missing, 3 not a regular file,
#             4 not readable, 5 empty search term, 6 not found

FIREWALL_LOG="case/logs/firewall.log"
IOC_FILE="intel/iocs.txt"

if [ $# -ne 2 ]; then
    echo "Usage: $0 <logfile> <ip_or_username>" >&2
    exit 1
fi

LOGFILE=$1
TERM_ARG=$2

if [ ! -e "$LOGFILE" ]; then
    echo "Error: '$LOGFILE' does not exist" >&2
    exit 2
fi

if [ ! -f "$LOGFILE" ]; then
    echo "Error: '$LOGFILE' is not a regular file" >&2
    exit 3
fi

if [ ! -r "$LOGFILE" ]; then
    echo "Error: '$LOGFILE' is not readable" >&2
    exit 4
fi

if [ -z "$TERM_ARG" ]; then
    echo "Error: the search term is empty" >&2
    exit 5
fi

if echo "$TERM_ARG" | grep -Eq '^[0-9]+(\.[0-9]+){3}$'; then
    echo "Search term $TERM_ARG looks like an IP address"

    COUNT=$(grep -cwF "$TERM_ARG" "$LOGFILE")
    echo "Occurrences in $LOGFILE: $COUNT"

    FAILED=$(grep "Failed password" "$LOGFILE" | grep -cwF "$TERM_ARG")
    if [ "$FAILED" -eq 0 ]; then
        echo "Risk: NONE (no failed attempts)"
    elif [ "$FAILED" -lt 5 ]; then
        echo "Risk: LOW ($FAILED failed attempts)"
    elif [ "$FAILED" -lt 15 ]; then
        echo "Risk: MEDIUM ($FAILED failed attempts)"
    elif [ "$FAILED" -lt 30 ]; then
        echo "Risk: HIGH ($FAILED failed attempts)"
    else
        echo "Risk: CRITICAL ($FAILED failed attempts)"
    fi

    if grep -qwF "$TERM_ARG" "$FIREWALL_LOG"; then
        echo "Firewall lines:"
        grep -wF "$TERM_ARG" "$FIREWALL_LOG" | sed 's/^/  /'
    else
        echo "Firewall: no lines for $TERM_ARG"
    fi

    if grep -qxF "$TERM_ARG" "$IOC_FILE"; then
        echo "IOC list: $TERM_ARG IS listed in $IOC_FILE"
    else
        echo "IOC list: $TERM_ARG is NOT listed in $IOC_FILE"
    fi
else
    echo "Search term $TERM_ARG looks like a username"

    COUNT=$(grep -c "for $TERM_ARG " "$LOGFILE")
    FAILS=$(grep -c "Failed password for $TERM_ARG " "$LOGFILE")
    ACCEPTS=$(grep -c "Accepted password for $TERM_ARG " "$LOGFILE")
    echo "Failed logins  : $FAILS"
    echo "Accepted logins: $ACCEPTS"

    if grep -q "^$TERM_ARG," intel/users.csv; then
        echo "$TERM_ARG: CURRENT account"
    elif grep -qx "$TERM_ARG" case/backups/users.old; then
        echo "$TERM_ARG: LEGACY account (only in the old backup list)"
    else
        echo "$TERM_ARG: UNKNOWN account (in neither list)"
    fi
fi

if [ "$COUNT" -gt 0 ]; then
    echo "Result: $TERM_ARG was found in $LOGFILE"
    exit 0
else
    echo "Result: $TERM_ARG was NOT found in $LOGFILE"
    exit 6
fi
