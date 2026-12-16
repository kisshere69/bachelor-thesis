# VRRP Failover Test 5 — Full Router1 Container Failure Under Concurrent Traffic

**Date:** 16 December 2026  
**Test type:** Full container failure / VRRP failover / concurrent traffic  
**Primary router:** Router1  
**Backup router:** Router3  
**Client:** Client1 (`192.168.10.11`)  
**Server:** Server (`192.168.20.10`)  
**Traffic:** Real-time UDP, Interactive UDP and Bulk TCP

## 1. Objective

Verify that the network recovers when the primary router container (`router1`) is stopped completely while three application traffic streams are running simultaneously.

The test evaluates:

- Bidirectional Layer 3 connectivity during and after failover.
- Continuity and recovery of concurrent UDP and TCP traffic.
- Router3's ability to forward traffic using the existing QoS configuration.
- HTB class and FQ-CoDel queue counters on Router3 after failover.

## 2. Initial configuration

Before the failure:

- Router1 operated as the primary VRRP router.
- Router3 operated as the backup VRRP router.
- Client-facing virtual IP: `192.168.10.250/24`.
- Transit virtual IP: `10.0.0.5/29`.
- Client1 used `192.168.10.250` as its default gateway.
- Router2 routed `192.168.10.0/24` through `10.0.0.5`.
- IP forwarding was enabled on the routers.
- HTB QoS was configured on Router3's transit interface (`eth1`).

The QoS policy on Router3 used a root bandwidth limit of **20 Mbit/s**, with three traffic classes:

| Class | Traffic type | Configured rate | Priority | Classification |
|---|---|---:|---:|---|
| `1:10` | Real-time | 5 Mbit/s | 0 | UDP destination port `5201` |
| `1:20` | Interactive | 10 Mbit/s | 1 | UDP destination port `5202` |
| `1:30` | Bulk | 5 Mbit/s | 2 | TCP destination port `5203` |

Each class used an FQ-CoDel leaf queue. The configured class rates add up to the 20 Mbit/s root rate; each class could borrow unused capacity up to the root ceiling.

## 3. Test procedure

Three iperf3 traffic streams were started from the clients to the server. Their recorded start times were:

| Traffic stream | Protocol / port | Start timestamp |
|---|---|---:|
| Bulk | TCP / `5203` | 12:21:22.0952 |
| Interactive | UDP / `5202` | 12:21:23.1507 |
| Real-time | UDP / `5201` | 12:21:23.9528 |

The first and last stream started approximately **1.86 seconds** apart.

The primary router container was then stopped:

| Event | Timestamp |
|---|---:|
| `docker stop router1` started | 12:22:13.059 |
| `docker stop router1` completed | 12:22:16.365 |
| Router3 VIP check recorded | 12:22:20.095 |
| Final Router3 HTB counters recorded | 12:24:30.403 |

The available timeline records the time of the VIP check, not the exact instant at which Router3 acquired the virtual IP addresses.

## 4. Traffic and connectivity results

### 4.1 Real-time UDP — port 5201

- Test duration: **180.001 s**
- Sender bitrate: **2.00003 Mbit/s**
- Receiver bitrate: **1.96425 Mbit/s**
- Received data: **44,195,856 bytes**
- Lost packets: **556**
- Packet loss: **1.789%**
- Jitter: **0.01654 ms**
- Out-of-order packets: **0**

The iperf3 test completed and receiver-side statistics were available. The receiver reported packet loss during the test.

### 4.2 Interactive UDP — port 5202

- Test duration: **180.000 s**
- Sender bitrate: **5.000 Mbit/s**
- Receiver bitrate: **4.91055 Mbit/s**
- Received data: **110,488,192 bytes**
- Lost packets: **1,390**
- Packet loss: **1.789%**
- Jitter: **0.00729 ms**
- Out-of-order packets: **0**

The iperf3 test completed and receiver-side statistics were available. The receiver reported packet loss during the test.

### 4.3 Bulk TCP — port 5203

- Test duration: **180.000 s**
- Sender bitrate: **11.989 Mbit/s**
- Receiver bitrate: **11.989 Mbit/s**
- Received data: **269,746,176 bytes**
- TCP retransmissions: **7,998**
- Mean RTT: **9.612 ms**
- Minimum RTT: **6.677 ms**
- Maximum RTT: **12.202 ms**

The TCP stream completed. The interval data shows a period of **0 Mbit/s throughput at approximately 44–45 seconds after the stream started**, corresponding to the Router1 shutdown/failover period. Throughput subsequently resumed.

### 4.4 Client1 → Server

- Successful replies recorded: **927**
- Sequence numbers observed: `1–943`
- Missing sequence numbers: **256–271** (16 sequence numbers).
- Last successful reply before the interruption: sequence **255** at `12:22:16.102`.
- First successful reply after the interruption: sequence **272** at `12:22:19.580`.
- RTT of successful replies:
  - Minimum: **0.040 ms**
  - Average: **2.314 ms**
  - Maximum: **8.840 ms**

Time between the last successful reply and the first successful reply after recovery: approximately **3.478 seconds**.

### 4.5 Server → Client1

- Successful replies recorded: **927**
- Sequence numbers observed: `1–943`
- Missing sequence numbers: **251–266** (16 sequence numbers).
- Last successful reply before the interruption: sequence **250** at `12:22:16.016`.
- First successful reply after the interruption: sequence **267** at `12:22:19.505`.
- RTT of successful replies:
  - Minimum: **0.045 ms**
  - Average: **2.264 ms**
  - Maximum: **9.080 ms**

Time between the last successful reply and the first successful reply after recovery: approximately **3.489 seconds**.

The ping logs were stopped manually and do not contain the standard final `ping` summaries. The sequence-gap percentages below are therefore calculated from the observed sequence range, not taken from a final `ping` summary:

- Client1 → Server: `16 / 943` sequence numbers missing (**approximately 1.70%**).
- Server → Client1: `16 / 943` sequence numbers missing (**approximately 1.70%**).

### 4.6 Interruption timeline

| Event | Timestamp |
|---|---:|
| Bulk TCP stream started | 12:21:22.0952 |
| Interactive UDP stream started | 12:21:23.1507 |
| Real-time UDP stream started | 12:21:23.9528 |
| `docker stop router1` started | 12:22:13.059 |
| `docker stop router1` completed | 12:22:16.365 |
| Last successful Server → Client1 reply before interruption | 12:22:16.016 |
| Last successful Client1 → Server reply before interruption | 12:22:16.102 |
| First successful Server → Client1 reply after interruption | 12:22:19.505 |
| First successful Client1 → Server reply after interruption | 12:22:19.580 |
| Router3 VIP check recorded | 12:22:20.095 |

The ICMP observations show a connectivity interruption of approximately **3.48 seconds** in both directions, measured from the last successful reply to the first successful reply after recovery. The first successful replies returned approximately **3.14–3.22 seconds after the `docker stop` command completed**.

## 5. Post-failure verification and QoS counters

Router3's HTB counters were captured in two snapshots:

- Initial snapshot: `vrrp-test-5-router3-htb-after.txt`
- Final snapshot: `vrrp-test-5-router3-htb-final.txt`, recorded at `12:24:30.403`

The following table compares the class counters between the two snapshots. The byte and packet values in the delta column are the differences between the recorded snapshots.

### 5.1 HTB class counter comparison

| HTB class | Initial bytes | Final bytes | Byte delta | Final packets | Class drops | Class overlimits |
|---|---:|---:|---:|---:|---:|---:|
| Root `1:1` | 2,405,152 | 327,679,732 | 325,274,580 | 221,486 | 0 | 25,098 |
| Real-time `1:10` | 256,280 | 33,727,640 | 33,471,360 | 22,636 | 0 | 0 |
| Interactive `1:20` | 640,700 | 84,317,610 | 83,676,910 | 56,589 | 0 | 0 |
| Bulk `1:30` | 1,508,172 | 209,634,482 | 208,126,310 | 142,261 | 0 | 34,372 |

The counters show that Router3 processed traffic in all three configured HTB classes between the two snapshots.

### 5.2 FQ-CoDel queue counters

The final FQ-CoDel counters reported:

| Traffic class | Bytes sent | Packets sent | Queue drops |
|---|---:|---:|---:|
| Real-time `1:10` | 33,726,150 | 22,635 | 0 |
| Interactive `1:20` | 84,317,610 | 56,589 | 0 |
| Bulk `1:30` | 209,625,398 | 142,255 | 1,272 |

The Bulk FQ-CoDel queue recorded **1,272 drops**. The Real-time and Interactive FQ-CoDel queues recorded no drops in the final snapshot.

The HTB class-level drop counters were zero for all classes. This does not contradict the Bulk FQ-CoDel drop count: the drops were recorded at the leaf queue level rather than in the HTB class-level counters.

The final Bulk queue also reported a backlog of approximately **10,598 bytes** (2 packets at the FQ-CoDel qdisc; 3 packets at the HTB class at the time of the snapshot).

### 5.3 Interpretation of shaping counters

The final HTB counters recorded:

- Root class `1:1`: **25,098 overlimit events**.
- Bulk class `1:30`: **34,372 overlimit events**.
- Real-time and Interactive classes: **0 class-level overlimit events**.
- Bulk class borrowing/lending counters: **25,190 borrowed** and **15,930 lent**.

Overlimit events indicate that the configured rate/ceiling constraints were reached and shaping was applied; they are not equivalent to packet drops. The borrowing counters indicate that capacity was shared between classes when available.

The counter snapshots do not provide a timestamped per-packet record and cannot independently identify the exact moment each packet traversed Router3. The deltas describe traffic processed between the two snapshots, not the full 180-second iperf3 test interval.

## 6. Conclusion

**The test confirms full-container failover with recovery of bidirectional Layer 3 connectivity and resumption of all three application traffic streams. QoS processing on Router3 was also observed after failover, but traffic continuity was not lossless.**

When the primary Router1 container was stopped:

1. ICMP connectivity was interrupted briefly in both directions.
2. Bidirectional ICMP replies resumed after an observed gap of approximately **3.48 seconds**.
3. All three iperf3 tests completed and produced receiver-side results.
4. Real-time and Interactive UDP streams reported **1.789% packet loss** each.
5. The Bulk TCP stream resumed after a zero-throughput interval around the failover period and completed with **7,998 retransmissions**.
6. Router3's HTB counters showed traffic processed in all three configured classes.
7. The Real-time and Interactive FQ-CoDel queues recorded no drops in the final counter snapshot; the Bulk FQ-CoDel queue recorded **1,272 drops**.

The results demonstrate that the backup router can take over forwarding after a complete failure of the primary router container while concurrent UDP and TCP traffic is active. However, the approximately 3.5-second connectivity interruption, UDP packet loss, TCP retransmissions and Bulk queue drops show that the transition is not seamless.

## 7. Limitations

- The exact instant when Router3 acquired both VRRP VIPs was not timestamped independently. The timeline records a later VIP check at `12:22:20.095`.
- The initial and final HTB snapshots are not both accompanied by independently recorded timestamps. Their counter deltas must therefore be interpreted as activity between snapshots, not as exact counters for the failover interval alone.
- The ping logs were stopped manually and do not contain final standard `ping` summaries. The reported missing-sequence percentages are calculated from the observed sequence range.
- The UDP packet-loss results are end-to-end iperf3 receiver measurements. They cannot be attributed exclusively to the failover event from these measurements alone.
- The FQ-CoDel drop counters and UDP packet-loss counters cover different measurement scopes and must not be treated as a one-to-one accounting of the same lost packets.
- The test covers failure of the Router1 container in a Docker-based laboratory topology. It does not evaluate Docker host failure, physical router failure or physical network redundancy.
- The results demonstrate forwarding recovery and observed QoS queue activity, but do not by themselves establish that QoS guarantees were maintained without degradation throughout the failover.
