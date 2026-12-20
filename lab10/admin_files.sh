#!/bin/bash

PATTERN=${1:-admin}

while IFS= read -r -d '' FILE; do
    echo "$FILE mentions $PATTERN ($(grep -c "$PATTERN" "$FILE") line(s))"
done < <(grep -rlZ "$PATTERN" case)
