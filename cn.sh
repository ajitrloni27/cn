
#!/usr/bin/env bash

LOGFILE="netlog.csv"
INTERVAL=1

echo "timestamp,interface,rx_kBps,tx_kBps" > "$LOGFILE"

declare -A RX TX

while true; do

    while read -r iface rx _ _ _ _ _ _ _ tx _; do

        [[ "$iface" == "Inter-"* || "$iface" == "face" ]] && continue

        iface=${iface%:}

        now=$(date +"%Y-%m-%d_%H:%M:%S")

        if [[ -n "${RX[$iface]}" ]]; then

            drx=$(awk -v a="$rx" \
                -v b="${RX[$iface]}" \
                -v t="$INTERVAL" \
                'BEGIN { printf "%.2f", (a-b)/1024/t }')

            dtx=$(awk -v a="$tx" \
                -v b="${TX[$iface]}" \
                -v t="$INTERVAL" \
                'BEGIN { printf "%.2f", (a-b)/1024/t }')

            printf "%s %-10s RX:%7s kB/s TX:%7s kB/s\n" \
                "$now" "$iface" "$drx" "$dtx"

            echo "$now,$iface,$drx,$dtx" >> "$LOGFILE"

        fi

        RX[$iface]=$rx
        TX[$iface]=$tx

    done < /proc/net/dev

    sleep "$INTERVAL"

done
