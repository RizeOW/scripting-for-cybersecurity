#!/bin/bash

# Exercise 1.1 - Accepted password lines in every log
for LOGFILE in case/logs/*.log; do
    echo "$LOGFILE: $(grep -c "Accepted password" "$LOGFILE") accepted logins"
done
