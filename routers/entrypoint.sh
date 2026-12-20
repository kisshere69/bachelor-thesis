#!/bin/sh

set -eu

log() {
    echo "[router-entrypoint] $*"
}

fail() {
    log "ERROR: $*"
    exit 1
}


# Identify router role
case "${ROUTER_ROLE:-}" in
    router1)
        EXPECTED_CLIENT_IP="192.168.10.254"
        EXPECTED_TRANSIT_IP="10.0.0.2"
        ;;
    router3)
        EXPECTED_CLIENT_IP="192.168.10.253"
        EXPECTED_TRANSIT_IP="10.0.0.4"
        ;;
    *)
        fail "Unknown or missing ROUTER_ROLE"
        ;;
esac

log "Starting ${ROUTER_ROLE}"


# Validate interfaces
ip link show eth0 >/dev/null 2>&1 || fail "eth0 not found"
ip link show eth1 >/dev/null 2>&1 || fail "eth1 not found"

# Validate assigned IP addresses
ip -4 addr show dev eth0 | grep -q "$EXPECTED_CLIENT_IP" \
    || fail "Unexpected eth0 address"

ip -4 addr show dev eth1 | grep -q "$EXPECTED_TRANSIT_IP" \
    || fail "Unexpected eth1 address"

log "Interface validation successful"



# Configure static route
ip route replace 192.168.20.0/24 via 10.0.0.3
log "Static route configured"


# Configure QoS
tc qdisc replace dev eth1 root handle 1: htb default 30

tc class replace dev eth1 parent 1: classid 1:1 htb rate 20mbit ceil 20mbit

tc class replace dev eth1 parent 1:1 classid 1:10 htb rate 5mbit ceil 20mbit prio 0
tc class replace dev eth1 parent 1:1 classid 1:20 htb rate 10mbit ceil 20mbit prio 1
tc class replace dev eth1 parent 1:1 classid 1:30 htb rate 5mbit ceil 20mbit prio 2

tc qdisc replace dev eth1 parent 1:10 fq_codel
tc qdisc replace dev eth1 parent 1:20 fq_codel
tc qdisc replace dev eth1 parent 1:30 fq_codel

tc filter replace dev eth1 protocol ip parent 1: prio 1 flower ip_proto udp dst_port 5201 flowid 1:10
tc filter replace dev eth1 protocol ip parent 1: prio 2 flower ip_proto udp dst_port 5202 flowid 1:20
tc filter replace dev eth1 protocol ip parent 1: prio 3 flower ip_proto tcp dst_port 5203 flowid 1:30

log "QoS configuration applied"


# Validate Keepalived configuration
keepalived --config-test -f /etc/keepalived/keepalived.conf \
    || fail "Invalid Keepalived configuration"

log "Keepalived configuration validated"


# Start Keepalived in foreground
log "Starting Keepalived"

exec keepalived --dont-fork --log-console \
    -f /etc/keepalived/keepalived.conf
