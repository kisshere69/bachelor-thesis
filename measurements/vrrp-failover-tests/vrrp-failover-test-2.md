# VRRP Failover Test 2 — Concurrent Traffic

**Date:** 15 December 2026  
**Status:** Pending results  
**Scenario:** Three concurrent traffic streams (Real-time, Interactive and Bulk) are transmitted while the primary router (Router1) loses its Keepalived process and Router3 takes over the virtual gateway IP.

## 1. Objective

Verify that the VRRP configuration maintains end-to-end connectivity when the Keepalived process on the primary router (Router1) is stopped under simultaneous Real-time, Interactive and Bulk traffic. Confirm that Router3 becomes MASTER, acquires the virtual IP address, and continues forwarding traffic between the clients and the server.

## 2. Test setup

- Primary router: Router1
- Backup router: Router3
- VRRP virtual router ID: `51`
- Virtual IP address: `192.168.10.250/24`
- Client1 (Real-time): `192.168.10.11`
- Client2 (Interactive): `192.168.10.12`
- Client3 (Bulk): `192.168.10.13`
- Destination server: `192.168.20.10`
- Default gateway for all clients: `192.168.10.250`
- Test duration: 120 seconds per iperf3 stream
- Warm-up exclusion: 5 seconds (`-O 5`)
- Failover trigger: stop Keepalived on Router1 approximately 30 seconds after starting the traffic streams

### Traffic configuration

| Client | Traffic type | Protocol | Offered load | Destination port |
|---|---|---|---:|---:|
| Client1 | Real-time | UDP | 2 Mbit/s | 5201 |
| Client2 | Interactive | UDP | 5 Mbit/s | 5202 |
| Client3 | Bulk | TCP | Maximum available | 5203 |

### QoS configuration

The same HTB configuration is applied to the egress transit interface (`eth1`) on both Router1 and Router3:

| Class | HTB class ID | Rate | Ceil | Priority | Classifier |
|---|---|---:|---:|---:|---|
| Real-time | `1:10` | 5 Mbit/s | 20 Mbit/s | 0 | UDP destination port 5201 |
| Interactive | `1:20` | 10 Mbit/s | 20 Mbit/s | 1 | UDP destination port 5202 |
| Bulk | `1:30` | 5 Mbit/s | 20 Mbit/s | 2 | TCP destination port 5203 |

Root HTB rate: 20 Mbit/s. Each class uses FQ-CoDel.

## 3. Test procedure

### 3.1. Start the traffic streams

Create the output directory:

```bash
mkdir -p measurements/vrrp-failover-tests
```

Start all three iperf3 clients from the repository root. The commands run in the background so that the traffic streams overlap:

```bash
docker exec client1 iperf3 \
  -c 192.168.20.10 \
  -p 5201 \
  -u -b 2M \
  -t 120 -O 5 -i 1 \
  -J > measurements/vrrp-failover-tests/vrrp-test-2-realtime.json 2> measurements/vrrp-failover-tests/vrrp-test-2-realtime.log &

docker exec client2 iperf3 \
  -c 192.168.20.10 \
  -p 5202 \
  -u -b 5M \
  -t 120 -O 5 -i 1 \
  -J > measurements/vrrp-failover-tests/vrrp-test-2-interactive.json 2> measurements/vrrp-failover-tests/vrrp-test-2-interactive.log &

docker exec client3 iperf3 \
  -c 192.168.20.10 \
  -p 5203 \
  -t 120 -O 5 -i 1 \
  -J > measurements/vrrp-failover-tests/vrrp-test-2-bulk.json 2> measurements/vrrp-failover-tests/vrrp-test-2-bulk.log &
```

### 3.2. Trigger VRRP failover

Approximately 30 seconds after starting the three streams, stop Keepalived on Router1:

```bash
sleep 30
docker exec router1 killall keepalived
```

Verify that Router3 has acquired the virtual IP address:

```bash
docker exec router3 ip -br addr
```

The expected result is that `192.168.10.250/24` appears on Router3's `eth0` interface. Router1 should no longer hold the virtual IP.

Wait for all three iperf3 processes to finish:

```bash
wait
```

### 3.3. Measure end-to-end connectivity

Run this command in a separate terminal during the traffic test, starting it shortly before the iperf3 streams:

```bash
docker exec client1 ping -D -i 0.2 -c 650 192.168.20.10 | tee measurements/vrrp-failover-tests/vrrp-test-2-ping.txt
```

The ping measurement is intended to capture packet loss and RTT variation around the failover event.

### 3.4. Collect router QoS counters

After the traffic test, collect HTB statistics from both routers:

```bash
docker exec router1 tc -s class show dev eth1
docker exec router1 tc -s filter show dev eth1

docker exec router3 tc -s class show dev eth1
docker exec router3 tc -s filter show dev eth1
```

Also record the final VRRP address ownership:

```bash
docker exec router1 ip -br addr
docker exec router3 ip -br addr
```

## 4. Results

The test was completed successfully. The results below summarize the iperf3 measurements, ICMP connectivity, VRRP failover observations and HTB counters.

### iperf3 results

| Indicator | Real-time (UDP) | Interactive (UDP) | Bulk (TCP) |
|---|---:|---:|---:|
| Sender throughput | 1.99998 Mbit/s | 5.00002 Mbit/s | 12.26832 Mbit/s |
| Receiver throughput | 1.99993 Mbit/s | 4.99994 Mbit/s | 12.25071 Mbit/s |
| Packet loss | 0% (0 packets) | 0% (0 packets) | N/A |
| Jitter | 0.00984 ms | 0.02658 ms | N/A |
| TCP retransmissions | N/A | N/A | 5,636 |
| TCP mean RTT | N/A | N/A | 9.936 ms |

### Ping results

| Indicator | Result |
|---|---:|
| Packets transmitted | 650 |
| Packets received | 642 |
| Packet loss | 1.23% |
| Minimum RTT | 0.087 ms |
| Average RTT | 2.439 ms |
| Maximum RTT | 10.074 ms |
| RTT standard deviation (mdev) | 1.857 ms |

### VRRP failover observations

- Failure condition: Keepalived process stopped on Router1 using `killall`.
- Router3 acquired the virtual IP address `192.168.10.250/24` on `eth0`.
- Router1 no longer owned the virtual IP after the failover.
- Client1 retained end-to-end connectivity with Server (`192.168.20.10`) during the test.
- The ping test recorded 1.23% packet loss across the full measurement period. The exact number of lost packets attributable to the failover event could not be isolated.
- Both UDP streams completed their 120-second tests with 0% packet loss.

### HTB counters

HTB counters were collected from both routers after the test.

| HTB class | Router1 bytes sent | Router1 packets | Router3 bytes sent | Router3 packets |
|---|---:|---:|---:|---:|
| Root `1:1` | 97,708,861 | 68,942 | 215,480,574 | 143,600 |
| Real-time `1:10` | 10,087,346 | 6,771 | 22,069,880 | 14,812 |
| Interactive `1:20` | 25,103,566 | 16,849 | 55,289,430 | 37,107 |
| Bulk `1:30` | 62,517,949 | 45,322 | 138,121,264 | 91,681 |

Additional observations:

- All HTB classes reported zero packet drops on both routers.
- The Bulk class recorded 9,082 overlimits on Router1 and 20,870 on Router3.
- The root class recorded 6,503 overlimits on Router1 and 14,528 on Router3.
- All three traffic classes recorded transmitted packets on Router3, confirming that the standby router processed traffic through its configured HTB hierarchy after acquiring the VIP.
- Both routers reported zero backlog after the test.

## 5. Conclusion

The test demonstrated successful VRRP failover under concurrent network traffic. After the Keepalived process was stopped on Router1, Router3 acquired the virtual IP address `192.168.10.250` and continued forwarding traffic between the client and server networks.

All three traffic streams completed their 120-second iperf3 tests. The Real-time UDP stream achieved approximately 2 Mbit/s with 0% packet loss and 0.00984 ms jitter. The Interactive UDP stream achieved approximately 5 Mbit/s with 0% packet loss and 0.02658 ms jitter. The Bulk TCP stream achieved an average receiver throughput of approximately 12.25 Mbit/s, with 5,636 TCP retransmissions.

The ICMP test recorded 1.23% packet loss and an average RTT of 2.439 ms. Since the ping measurement covered the entire test period, the exact number of losses caused specifically by the VRRP transition could not be determined.

HTB counters confirmed that Router3 processed traffic through all three configured QoS classes after becoming the active gateway. No packet drops were reported by the HTB classes on either router. These results demonstrate that the QoS configuration was present and processing traffic on the backup router after failover.

Overall, the test confirms that the software-router infrastructure maintained end-to-end connectivity during a Keepalived process failure under concurrent traffic conditions. It also demonstrates that the configured QoS hierarchy continued processing traffic after Router3 became the active gateway.

The test was limited to a Keepalived process failure on Router1. Full container failure, host failure and failback behaviour were not evaluated.

## 6. Test scope and limitations

- **Failure condition tested:** Keepalived process stopped on Router1 using `killall`.
- **Failover condition verified:** Router3 acquired the virtual IP address `192.168.10.250`.
- **Traffic condition:** Real-time UDP, Interactive UDP and Bulk TCP ran concurrently for 120 seconds.
- **QoS configuration:** HTB with FQ-CoDel and Flower filters configured on `eth1` of both routers.
- **Connectivity measurement:** ICMP from Client1 to `192.168.20.10`.
- **QoS verification:** HTB class counters collected from Router1 and Router3 after the test.
- **Not covered by this test:** Full Router1 container failure, host failure and failback from Router3 to Router1.
- **Measurement limitation:** The aggregate ping statistics do not isolate packet loss specifically during the VRRP transition. The HTB counters confirm traffic processing on Router3 but do not independently establish the precise QoS performance difference before and after failover.