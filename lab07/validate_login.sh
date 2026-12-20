#!/bin/bash

# validate_login.sh - where does an account come from, and how was it used?
# Exit codes: 0 current, 1 no username, 2 legacy, 3 unknown

AUTH_LOG="case/logs/auth.log"
USERS="intel/users.csv"
OLD_USERS="case/backups/users.old"
PASSWORDS="case/evidence/passwords.txt"

read -p "Enter a username: " USERNAME

if [ -z "$USERNAME" ]; then
    echo "Error: no username entered" >&2
    exit 1
fi

# Where does the account come from?
if grep -q "^$USERNAME," "$USERS"; then
    SOURCE="CURRENT"
    ROLE=$(grep "^$USERNAME," "$USERS" | cut -d',' -f2)
    STATUS=$(grep "^$USERNAME," "$USERS" | cut -d',' -f3)
    echo "$USERNAME: CURRENT account (role: $ROLE, status: $STATUS)"
elif grep -qx "$USERNAME" "$OLD_USERS"; then
    SOURCE="LEGACY"
    echo "$USERNAME: LEGACY account (only in the old backup list)"
else
    SOURCE="UNKNOWN"
    echo "$USERNAME: UNKNOWN account (in neither list)"
fi

# Login counts
FAILED=$(grep -c "Failed password for $USERNAME " "$AUTH_LOG")
ACCEPTED=$(grep -c "Accepted password for $USERNAME " "$AUTH_LOG")
echo "Failed logins  : $FAILED"
echo "Accepted logins: $ACCEPTED"

# Risk level (risk_level.sh thresholds)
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

# Warnings
if [ "$SOURCE" = "CURRENT" ] && [ "$STATUS" = "disabled" ] && [ "$ACCEPTED" -gt 0 ]; then
    echo "WARNING: disabled account $USERNAME has $ACCEPTED accepted login(s)"
fi

if [ "$SOURCE" != "CURRENT" ] && [ "$FAILED" -gt 0 ]; then
    echo "WARNING: $SOURCE account $USERNAME was targeted by $FAILED failed login(s) - attacker is guessing account names"
fi

if [ "$SOURCE" = "CURRENT" ] && [ "$ACCEPTED" -gt 0 ] && grep -q "^$USERNAME:" "$PASSWORDS"; then
    echo "WARNING: $USERNAME has accepted logins AND a plaintext password in $PASSWORDS"
fi

if [ "$SOURCE" = "CURRENT" ]; then
    exit 0
elif [ "$SOURCE" = "LEGACY" ]; then
    exit 2
else
    exit 3
fi
