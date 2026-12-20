#!/bin/bash

CLIENTS=$(awk '{print $1}' case/logs/access.log | sort -u)

for IP in $CLIENTS; do
    COUNT=$(grep -c "^$IP " case/logs/access.log)
    if [[ "$IP" == 192.168.* || "$IP" == 10.* ]]; then
        SCOPE="internal"
    else
        SCOPE="external"
    fi
    if grep -qxF "$IP" intel/iocs.txt; then
        echo "$IP ($COUNT requests, $SCOPE): already in IOC list"
    else
        echo "$IP ($COUNT requests, $SCOPE): NOT in IOC list"
    fi
done
