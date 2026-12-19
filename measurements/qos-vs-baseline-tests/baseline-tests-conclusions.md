# Baseline Tests A and B — Experimental Results and Conclusions

## 1. Purpose

The baseline experiments establish reference network behaviour before applying QoS mechanisms. They provide two different conditions:

- **Baseline A**: one Real-time UDP stream is transmitted through the network without competing traffic.
- **Baseline B**: Real-time UDP, Interactive UDP and Bulk TCP streams operate simultaneously through a shared 20 Mbit/s bottleneck. Traffic is shaped by TBF, without traffic classification or per-class prioritisation.


## 2. Experimental environment

The experiments were conducted in the local Docker-based routed network. The bottleneck was configured on Router1, interface `eth1`.

### 2.1 Baseline A

- Traffic: Real-time UDP.
- Source: Client1 (`192.168.10.11`).
- Destination: Server (`192.168.20.10`), UDP port `5201`.
- Offered bitrate: 2 Mbit/s.
- iperf3 test duration: approximately 180 seconds.
- ICMP measurements: Client1 to Server, approximately 185 seconds.
- No competing traffic stream was included in this test.

### 2.2 Baseline B

The bottleneck was configured using Linux TBF:

```bash
docker exec router1 tc qdisc replace dev eth1 root tbf rate 20mbit burst 32kb latency 50ms
```

TBF parameters:

| Parameter | Value |
|---|---:|
| Rate | 20 Mbit/s |
| Burst | 32 KB |
| Latency parameter | 50 ms |
| Traffic classification | None |
| Per-class prioritisation | None |

Three traffic streams were executed concurrently for 65 seconds, with a 5-second warm-up period omitted from iperf3 statistics.

| Traffic type | Source | Protocol | Offered load | Destination port |
|---|---|---|---:|---:|
| Real-time | Client1 | UDP | 2 Mbit/s | 5201 |
| Interactive | Client2 | UDP | 5 Mbit/s | 5202 |
| Bulk | Client3 | TCP | Maximum available | 5203 |

ICMP was measured concurrently from Client1 to Server.

## 3. Baseline A — single UDP stream

### 3.1 iperf3 results

| Metric | Result |
|---|---:|
| Protocol | UDP |
| Offered bitrate | 2.000 Mbit/s |
| Sender bitrate | 2.00003 Mbit/s |
| Receiver bitrate | 2.00003 Mbit/s |
| Received data | 45,000,944 bytes |
| Packets | 31,078 |
| Lost packets | 0 |
| Packet loss | 0% |
| Jitter | 0.006216 ms |
| Out-of-order packets | 0 |
| Test duration | 180.001 s |

Across the 180 active one-second intervals, receiver throughput remained close to the configured 2 Mbit/s target. The measured interval throughput ranged from approximately 1.992 to 2.006 Mbit/s.

### 3.2 ICMP results

| Metric | Result |
|---|---:|
| Packets transmitted | 906 |
| Packets received | 906 |
| Packet loss | 0% |
| Minimum RTT | 0.040 ms |
| Average RTT | 0.060 ms |
| Maximum RTT | 0.200 ms |
| RTT standard deviation (mdev) | 0.011 ms |
| Measurement duration | 184.797 s |

No missing ICMP sequence numbers were observed.

### 3.3 Baseline A findings

- No UDP packet loss or out-of-order packets were recorded, and the measured jitter was very low. 
- ICMP measurements also showed consistently low round-trip latency.

## 4. Baseline B — concurrent traffic under TBF

### 4.1 iperf3 results

| Metric | Real-time UDP | Interactive UDP | Bulk TCP |
|---|---:|---:|---:|
| Offered bitrate | 2.000 Mbit/s | 5.000 Mbit/s | Maximum available |
| Sender bitrate | 1.99993 Mbit/s | 5.00001 Mbit/s | 12.486 Mbit/s |
| Receiver bitrate | 1.99786 Mbit/s | 4.99656 Mbit/s | 12.477 Mbit/s |
| Received data | 16,245,112 bytes | 40,627,984 bytes | 101,449,728 bytes |
| Packet loss | 0.107% (12 packets) | 0.093% (26 packets) | N/A |
| Receiver jitter | 0.930 ms | 2.046 ms | N/A |
| Out-of-order packets | 0 | 0 | N/A |
| TCP retransmissions | N/A | N/A | 240 |
| TCP mean RTT | N/A | N/A | 54.110 ms |

The combined receiver throughput was approximately **19.471 Mbit/s**.

### 4.2 ICMP results under concurrent load

| Metric | Result |
|---|---:|
| Packets transmitted | 350 |
| Packets received | 350 |
| Packet loss | 0% |
| Minimum RTT | 0.053 ms |
| Average RTT | 51.931 ms |
| Maximum RTT | 62.507 ms |
| RTT standard deviation (mdev) | 8.161 ms |
| Measurement duration | 70.039 s |

- The first four ICMP replies had RTT values between **0.053** and **0.077** **ms**.
- Subsequent replies were mostly in the range of approximately **40–62** **ms**. 

### 4.3 TBF queue counters

The final `tc -s qdisc show dev eth1` output was:

```text
qdisc tbf 8001: root refcnt 17 rate 20Mbit burst 32Kb lat 50ms
 Sent 177461144 bytes 118923 pkt (dropped 87, overlimits 167819 requeues 0)
 backlog 0b 0p requeues 0
```

| Counter | Result |
|---|---:|
| Configured rate | 20 Mbit/s |
| Bytes sent | 177,461,144 |
| Packets sent | 118,923 |
| Packets dropped | 87 |
| Overlimits | 167,819 |
| Requeues | 0 |
| Backlog at snapshot time | 0 bytes / 0 packets |


### 4.4 Baseline B findings

- All three traffic streams operated simultaneously and achieved receiver throughput close to their expected aggregate capacity. 
- The UDP streams received nearly all of their offered bitrate, although both recorded a small amount of packet loss. 
- The TCP stream achieved approximately 12.477 Mbit/s and recorded 240 retransmissions.
- The most significant observation was the increase in ICMP latency. 
- Average RTT increased from 0.060 ms in the single-flow Baseline A measurement to 51.931 ms in Baseline B. 

## 5. Overall conclusions


1. Baseline A confirms basic forwarding performance under a single UDP flow. The receiver achieved approximately 2 Mbit/s, with no packet loss, very low jitter and an average ICMP RTT of 0.060 ms.

2. Baseline B demonstrates the effect of concurrent traffic on a link with bottleneck shaped by TBF. The three streams achieved approximately 19.471 Mbit/s combined receiver throughput. Both UDP streams experienced small packet loss, while the TCP stream recorded retransmissions.

3. Latency increased significantly under concurrent load. The average ICMP RTT reached 51.931 ms, compared with 0.060 ms in Baseline A. This is consistent with increased queueing delay when traffic shares a rate-limited link without class-based prioritisation.