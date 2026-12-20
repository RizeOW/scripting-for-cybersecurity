#!/bin/bash

# Exercise 4.1 - test grep directly in the if
if grep -q "sqlmap" case/logs/access.log; then
    echo "Scanning tool activity detected"
else
    echo "No scanning tool activity"
fi

# Exercise 4.2 - the same decision with an explicit $? check
grep -q "sqlmap" case/logs/access.log
if [ $? -eq 0 ]; then
    echo "Scanning tool activity detected"
else
    echo "No scanning tool activity"
fi
