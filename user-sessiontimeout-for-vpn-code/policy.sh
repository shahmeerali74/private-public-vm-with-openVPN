#!/bin/bash
USERNAME="$common_name"
TIMEOUT=$(grep -w "$USERNAME" /etc/openvpn/server/scripts/user_timeouts.conf | awk '{print $2}')

if [ -z "$TIMEOUT" ]; then
    TIMEOUT=0
fi

echo "[$(date)] User=$USERNAME Timeout=$TIMEOUT" >> /var/log/openvpn_policy.log

if [ "$TIMEOUT" -gt 0 ]; then
    (
        sleep $TIMEOUT
        echo "[$(date)] Disconnecting user=$USERNAME" >> /var/log/openvpn_policy.log

        # Send kill and close connection (-q 1 makes nc quit 1s after sending)
        printf "kill $USERNAME\n" | nc -q 1 127.0.0.1 7505

        # Optional: log status after kill
        printf "status\n" | nc -q 1 127.0.0.1 7505 >> /var/log/openvpn_policy.log
    ) &
else
    echo "[$(date)] User=$USERNAME has no timeout" >> /var/log/openvpn_policy.log
fi
