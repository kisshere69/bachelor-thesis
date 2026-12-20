# START SCRIPT
#./routers/qos-profile-v2.sh 3mbit 7mbit 10mbit fq_codel

#!/usr/bin/env bash
set -euo pipefail

if [[ $# -ne 4 ]]; then
    echo "Usage: $0 RT_RATE INTERACTIVE_RATE BULK_RATE QDISC"
    exit 1
fi

RT_RATE="$1"
INTERACTIVE_RATE="$2"
BULK_RATE="$3"
QDISC="$4"

for rate in "$RT_RATE" "$INTERACTIVE_RATE" "$BULK_RATE"; do
    [[ "$rate" =~ ^[0-9]+(kbit|mbit)$ ]] || {
        echo "Invalid rate: $rate"
        exit 1
    }
done

case "$QDISC" in
    fq_codel|pfifo) ;;
    *)
        echo "Unsupported qdisc: $QDISC"
        exit 1
        ;;
esac

for router in router1 router3; do
    echo "Applying QoS profile on $router"

    docker exec "$router" sh -eu -c "
        # Remove existing QoS hierarchy and counters
        tc qdisc del dev eth1 root 2>/dev/null || true

        # Create HTB root
        tc qdisc add dev eth1 root handle 1: htb default 30

        # Create HTB classes
        tc class add dev eth1 parent 1: classid 1:1 htb rate 20mbit ceil 20mbit

        tc class add dev eth1 parent 1:1 classid 1:10 htb rate $RT_RATE ceil 20mbit prio 0
        tc class add dev eth1 parent 1:1 classid 1:20 htb rate $INTERACTIVE_RATE ceil 20mbit prio 1
        tc class add dev eth1 parent 1:1 classid 1:30 htb rate $BULK_RATE ceil 20mbit prio 2

        # Attach queue disciplines
        tc qdisc add dev eth1 parent 1:10 $QDISC
        tc qdisc add dev eth1 parent 1:20 $QDISC
        tc qdisc add dev eth1 parent 1:30 $QDISC

        # Configure traffic classification
        tc filter add dev eth1 protocol ip parent 1: prio 1 flower ip_proto udp dst_port 5201 flowid 1:10
        tc filter add dev eth1 protocol ip parent 1: prio 2 flower ip_proto udp dst_port 5202 flowid 1:20
        tc filter add dev eth1 protocol ip parent 1: prio 3 flower ip_proto tcp dst_port 5203 flowid 1:30
    "

    echo "$router: QoS successfully configured"
done

echo "QoS profile successfully applied to both routers."