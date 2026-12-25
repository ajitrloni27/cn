
#!/usr/bin/env bash

LOGFILE="netlog.csv"
INTERVAL=1

echo "timestamp,interface,rx_kBps,tx_kBps" > "$LOGFILE"

declare -A RX TX

while true; do

    while read -r iface rx _ _ _ _ _ _ tx _; do

        [[ "$iface" == "Inter-"* || "$iface" == "face" ]] && continue

        iface=${iface%:}

        now=$(date +"%Y-%m-%d_%H:%M:%S")

        # Calculate traffic speed
        if [[ -n "${RX[$iface]}" ]]; then

            drx=$(( (rx - RX[$iface]) / 1024 / INTERVAL ))
            dtx=$(( (tx - TX[$iface]) / 1024 / INTERVAL ))

            printf "%s %-10s RX:%7d kB/s TX:%7d kB/s\n" \
                "$now" "$iface" "$drx" "$dtx"

            echo "$now,$iface,$drx,$dtx" >> "$LOGFILE"

        fi

        RX[$iface]=$rx
        TX[$iface]=$tx

    done < /proc/net/dev

    sleep "$INTERVAL"

done
