#!/bin/bash

COUNT=$1

# Fixed: the most specific condition (-ge 10) is checked first
if [ "$COUNT" -ge 10 ]; then
    echo "At least 10"
elif [ "$COUNT" -ge 0 ]; then
    echo "Non-negative"
else
    echo "Negative"
fi
