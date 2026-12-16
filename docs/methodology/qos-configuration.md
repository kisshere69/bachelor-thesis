## QoS implmentation

QoS is implemented with Linux Traffic Control (`tc`) on the transit interface (`eth1`) of Router1 and Router3. 

Both routers use an identical QoS configuration to ensure consistent traffic handling during normal operation and VRRP failover.

The implementation combines:
- **HTB (Hierarchical Token Bucket)** for bandwidth allocation, traffic shaping and prioritisation.
- **FQ-CoDel (Fair Queue Controlled Delay)** for queue management and reducing bufferbloat.
- **Flower filters** for traffic classification based on IP protocol and destination port.

## QoS Architecture

The QoS implementation uses HTB structure with 1 root class and 3 child classes.

| HTB class | Traffic type | Configured rate | Ceiling | Priority |
|---|---|---:|---:|---:|
| `1:1` | Root | 20 Mbit/s | 20 Mbit/s | - |
| `1:10` | Real-time | 5 Mbit/s | 20 Mbit/s | 0 |
| `1:20` | Interactive | 10 Mbit/s | 20 Mbit/s | 1 |
| `1:30` | Bulk | 5 Mbit/s | 20 Mbit/s | 2 |

Each child class uses FQ-CoDel as its leaf queue.

The configured HTB rates define the minimum bandwidth allocation under contention. Child classes can borrow unused bandwidth from the parent class, up to their configured ceiling.

The sum of the configured child class rates equals the root class rate of 20 Mbit/s.

## Traffic Classification and Allocation

Traffic classification is performed using Linux `flower` filters. Packets are assigned to HTB classes based on their transport protocl (TCP or UDP) and destination port.

| Traffic type | Protocol | Destination port | HTB class |
|---|---|---:|---|
| Real-time | UDP | 5201 | `1:10` |
| Interactive | UDP | 5202 | `1:20` |
| Bulk | TCP | 5203 | `1:30` |
| Unmatched traffic | Any | Any | `1:30` (default) |

The root qdisc uses `default 30`, meaning that traffic which does not match any explicitly configured filter is assigned to the Bulk class (`1:30`).

The configured priorities determine the order in which HTB classes compete for available bandwidth when traffic exceeds their allocated rates.

## QoS Configuration

### 1. Configure the Root HTB qdisc
```bash
docker exec router1 tc qdisc replace dev eth1 root handle 1: htb default 30
docker exec router3 tc qdisc replace dev eth1 root handle 1: htb default 30
```

### 2. Create the Root HTB Class
```bash
docker exec router1 tc class add dev eth1 parent 1: classid 1:1 htb rate 20mbit ceil 20mbit
docker exec router3 tc class add dev eth1 parent 1: classid 1:1 htb rate 20mbit ceil 20mbit
```

### 3. Create Child HTB Classes
```bash
docker exec router1 tc class add dev eth1 parent 1:1 classid 1:10 htb rate 5mbit ceil 20mbit prio 0
docker exec router1 tc class add dev eth1 parent 1:1 classid 1:20 htb rate 10mbit ceil 20mbit prio 1
docker exec router1 tc class add dev eth1 parent 1:1 classid 1:30 htb rate 5mbit ceil 20mbit prio 2

docker exec router3 tc class add dev eth1 parent 1:1 classid 1:10 htb rate 5mbit ceil 20mbit prio 0
docker exec router3 tc class add dev eth1 parent 1:1 classid 1:20 htb rate 10mbit ceil 20mbit prio 1
docker exec router3 tc class add dev eth1 parent 1:1 classid 1:30 htb rate 5mbit ceil 20mbit prio 2
```

### 4. Attach FQ-CoDel Leaf Queues
```bash
docker exec router1 tc qdisc add dev eth1 parent 1:10 handle 110: fq_codel
docker exec router1 tc qdisc add dev eth1 parent 1:20 handle 120: fq_codel
docker exec router1 tc qdisc add dev eth1 parent 1:30 handle 130: fq_codel

docker exec router3 tc qdisc add dev eth1 parent 1:10 handle 110: fq_codel
docker exec router3 tc qdisc add dev eth1 parent 1:20 handle 120: fq_codel
docker exec router3 tc qdisc add dev eth1 parent 1:30 handle 130: fq_codel
```

### 5. Configure Flower Traffic Classification Filters
```bash
docker exec router1 tc filter add dev eth1 protocol ip parent 1: prio 10 flower ip_proto udp dst_port 5201 classid 1:10
docker exec router1 tc filter add dev eth1 protocol ip parent 1: prio 20 flower ip_proto udp dst_port 5202 classid 1:20
docker exec router1 tc filter add dev eth1 protocol ip parent 1: prio 30 flower ip_proto tcp dst_port 5203 classid 1:30

docker exec router3 tc filter add dev eth1 protocol ip parent 1: prio 10 flower ip_proto udp dst_port 5201 classid 1:10
docker exec router3 tc filter add dev eth1 protocol ip parent 1: prio 20 flower ip_proto udp dst_port 5202 classid 1:20
docker exec router3 tc filter add dev eth1 protocol ip parent 1: prio 30 flower ip_proto tcp dst_port 5203 classid 1:30
```
---

## QoS Configuration Validation (Router1 & Router3)

### Check qdiscs and queue statistics
```bash
docker exec router1 tc -s qdisc show dev eth1
docker exec router3 tc -s qdisc show dev eth1
```

### Check HTB classes and bandwidth allocation
```bash
docker exec router1 tc class show dev eth1
docker exec router3 tc class show dev eth1
```

### Check traffic classification filters
```bash
docker exec router1 tc filter show dev eth1
docker exec router3 tc filter show dev eth1
```


## QoS Behaviour During VRRP Failover

Router1 and Router3 maintain identical QoS configurations on their transit interfaces (`eth1`).

During normal operation, Router1 processes traffic as the active VRRP router. If Router1 becomes unavailable, Router3 acquires the synchronized VRRP virtual IP addresses and continues forwarding traffic.

This design allows QoS policies to remain available after failover without requiring Router2 or the clients to change their routing configuration.