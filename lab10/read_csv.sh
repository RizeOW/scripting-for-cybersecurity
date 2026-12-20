#!/bin/bash

# Usage: ./read_csv.sh               all accounts
#        ./read_csv.sh disabled      only disabled accounts (Exercise 2.3)
#        ./read_csv.sh dept Security only accounts in that department (Exercise 2.4)

FILTER=$1
VALUE=$2
FIRST_LINE=1

while IFS=',' read -r USERNAME ROLE STATUS DEPT; do
    if [ "$FIRST_LINE" -eq 1 ]; then
        FIRST_LINE=0
        continue
    fi
    DEPT=${DEPT%$'\r'}

    if [ "$FILTER" = "disabled" ] && [ "$STATUS" != "disabled" ]; then
        continue
    fi
    if [ "$FILTER" = "dept" ] && [ "$DEPT" != "$VALUE" ]; then
        continue
    fi

    echo "User: $USERNAME | role: $ROLE | status: $STATUS | dept: [$DEPT]"
done < intel/users.csv
