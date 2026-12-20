#!/bin/bash

# file_survey.sh - survey every file in case/evidence, case/scripts and case/logs
# Usage: ./file_survey.sh

IOC_FILE="intel/iocs.txt"

SURVEYED=0
FLAGGED=0
IOC_TOTAL=0

for FILE in case/evidence/* case/scripts/* case/logs/*; do
    [ -f "$FILE" ] || continue
    SURVEYED=$((SURVEYED + 1))

    SIZE=$(wc -c < "$FILE")
    TYPE=$(file -b "$FILE")
    HASH=$(sha256sum "$FILE" | awk '{print $1}')

    echo "=== $FILE"
    echo "  size   : $SIZE bytes"
    echo "  type   : $TYPE"
    if [[ "$TYPE" == *text* ]]; then
        echo "  lines  : $(wc -l < "$FILE")"
    fi
    echo "  sha256 : $HASH"

    # Extension versus content (magic_check.sh logic)
    if [[ "$FILE" == *.png ]]; then
        EXPECT="PNG"
    elif [[ "$FILE" == *.zip ]]; then
        EXPECT="Zip"
    elif [[ "$FILE" == *.txt || "$FILE" == *.md ]]; then
        EXPECT="text"
    elif [[ "$FILE" == *.bin ]]; then
        EXPECT="empty"
    elif [[ "$FILE" == *.dat ]]; then
        EXPECT="data"
    elif [[ "$FILE" == *.sh ]]; then
        EXPECT="shell script"
    elif [[ "$FILE" == *.py ]]; then
        EXPECT="Python"
    else
        EXPECT=""
    fi

    if [ -n "$EXPECT" ] && [[ "$TYPE" != *"$EXPECT"* ]]; then
        echo "  !! extension suggests $EXPECT, but detected: $TYPE"
        FLAGGED=$((FLAGGED + 1))
    fi

    # IOC matches for log files
    if [[ "$FILE" == *.log ]]; then
        MATCHES=0
        for INDICATOR in $(cat "$IOC_FILE"); do
            if grep -qwF "$INDICATOR" "$FILE"; then
                MATCHES=$((MATCHES + 1))
            fi
        done
        echo "  IOCs   : $MATCHES indicator(s) from $IOC_FILE appear in this log"
        IOC_TOTAL=$((IOC_TOTAL + MATCHES))
    fi
done

echo ""
echo "Files surveyed    : $SURVEYED"
echo "Files flagged (!!): $FLAGGED"
echo "Total IOC matches : $IOC_TOTAL"
