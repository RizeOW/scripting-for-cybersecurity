#!/bin/bash

PORT_22=0
PORT_80=0
PORT_443=0
PORT_OTHER=0

while read -r ACTION SRC ARROW DST; do
    [ "$ACTION" = "BLOCK" ] || continue
    PORT=${DST##*:}
    echo "$ACTION from $SRC to port $PORT"
    if [ "$PORT" -eq 22 ]; then
        PORT_22=$((PORT_22 + 1))
    elif [ "$PORT" -eq 80 ]; then
        PORT_80=$((PORT_80 + 1))
    elif [ "$PORT" -eq 443 ]; then
        PORT_443=$((PORT_443 + 1))
    else
        PORT_OTHER=$((PORT_OTHER + 1))
    fi
done < case/logs/firewall.log

echo "Blocked connections per destination port:"
echo "  22    : $PORT_22"
echo "  80    : $PORT_80"
echo "  443   : $PORT_443"
echo "  other : $PORT_OTHER"
