# Baseline and QoS Tests — Comparative Results and Conclusions

## 1. Purpose

The baseline tests established reference network behaviour before applying QoS mechanisms. 

QoS Tests A and B evaluated the same concurrent traffic scenario using HTB traffic classification and FQ-CoDel.

The most relevant comparison is between **Baseline B** and **QoS Tests A/B**, because all three used the same concurrent traffic profiles and a nominal 20 Mbit/s bottleneck. 

Baseline A is included as a reference for network behaviour under a single UDP flow without competing traffic.

## 2. Experimental configurations

| Test | Configuration | Traffic scenario |
|---|---|---|
| Baseline A | N/A; single UDP stream | Real-time UDP |
| Baseline B | TBF, 20 Mbit/s; no traffic classification | Real-time UDP, Interactive UDP and Bulk TCP concurrently |
| QoS A | HTB, 20 Mbit/s; three traffic classes with FQ-CoDel | Real-time UDP, Interactive UDP and Bulk TCP concurrently |
| QoS B | HTB, 20 Mbit/s; same policy as QoS A | Real-time UDP, Interactive UDP and Bulk TCP concurrently |

- The concurrent traffic profiles were **Real-time UDP** at **2 Mbit/s**, **Interactive UDP** at **5 Mbit/s**, and **maximum-available** for **Bulk TCP**. 
- Each iperf3 test lasted 65 seconds, with a 5-second warm-up.

## 3. Comparative results

### 3.1. Throughput, packet loss and latency

| Metric | Baseline A | Baseline B | QoS A | QoS B |
|---|---:|---:|---:|---:|
| Real-time UDP receiver | 2.00003 Mbit/s | 1.99786 Mbit/s | 1.99974 Mbit/s | 1.99992 Mbit/s |
| Real-time UDP loss | — | 0.107% | 0% | 0% |
| Real-time UDP jitter | 0.006216 ms | 0.929767 ms | 0.010695 ms | 0.008518 ms |
| Interactive UDP receiver | — | 4.99656 Mbit/s | 5.00001 Mbit/s | 4.99999 Mbit/s |
| Interactive UDP loss | — | 0.093% | 0% | 0% |
| Interactive UDP jitter | — | 2.046475 ms | 0.024109 ms | 0.006984 ms |
| Bulk TCP receiver | — | 12.477 Mbit/s | 12.35630 Mbit/s | 12.34084 Mbit/s |
| TCP retransmissions | — | 240 | 2,966 | 2,920 |
| TCP mean RTT | — | 54.110 ms | 10.072 ms | 9.803 ms |
| ICMP average RTT | 0.060 ms | 51.931 ms | 2.675 ms | 2.371 ms |
| ICMP packet loss | 0% | 0% | 0.571% | 1.429% |

The combined receiver throughput in the concurrent tests was:

| Test | Throughput |
|---|---:|
| Baseline B | 19.471 Mbit/s |
| QoS A | 19.356 Mbit/s |
| QoS B | 19.341 Mbit/s |

The aggregate throughput remained similar across Baseline B and both QoS tests. The main differences were observed in latency-related metrics and UDP packet delivery.

### 3.2. Main observations

- Both QoS tests recorded zero packet loss for the Real-time and Interactive streams. Baseline B recorded small losses in both streams.
- Real-time jitter fell from 0.930 ms in Baseline B to 0.011 ms in QoS A and 0.009 ms in QoS B. Interactive jitter fell from 2.046 ms to 0.024 ms and 0.007 ms, respectively.
- Mean TCP RTT fell from 54.110 ms in Baseline B to approximately 10 ms in the QoS tests. 
- Average ICMP RTT fell from 51.931 ms to 2.675 ms in QoS A and 2.371 ms in QoS B.
- The receiver bitrate decreased slightly from 12.477 Mbit/s in Baseline B to approximately 12.34 Mbit/s in the QoS tests.
- The QoS tests recorded 2,966 and 2,920 retransmissions, compared with 240 in Baseline B.
- Baseline B recorded no ICMP loss, while QoS A and B recorded 0.571% and 1.429%, respectively. ICMP was not assigned a dedicated QoS class and was handled by the default Bulk class.

## 4. Interpretation

The results indicate that the HTB/FQ-CoDel configuration changed how the shared bottleneck handled concurrent traffic without materially changing the total receiver throughput. 

The most consistent improvement was observed in the UDP streams: both achieved their configured bitrates with no recorded packet loss and substantially lower jitter than in Baseline B.

The reduction in TCP and ICMP average RTT is also consistent with lower queueing delay under the QoS configuration. However, the increase in TCP retransmissions means that the results do not demonstrate an improvement across every metric. 

## 5. Overall conclusions

1. Both QoS tests recorded zero packet loss for the Real-time and Interactive streams. Baseline B recorded small losses in both streams.
2. Real-time jitter fell from 0.930 ms in Baseline B to 0.011 ms in QoS A and 0.009 ms in QoS B. Interactive jitter fell from 2.046 ms to 0.024 ms and 0.007 ms, respectively.
3. Mean TCP RTT fell from 54.110 ms in Baseline B to approximately 10 ms in the QoS tests. 
4. Average ICMP RTT fell from 51.931 ms to 2.675 ms in QoS A and 2.371 ms in QoS B.
5. The receiver bitrate decreased slightly from 12.477 Mbit/s in Baseline B to approximately 12.34 Mbit/s in the QoS tests.
6. The QoS tests recorded 2,966 and 2,920 retransmissions, compared with 240 in Baseline B.
7. Baseline B recorded no ICMP loss, while QoS A and B recorded 0.571% and 1.429%, respectively. ICMP was not assigned a dedicated QoS class and was handled by the default Bulk class.

**Overall conclusion:** Compared with the shared TBF bottleneck in Baseline B, the HTB/FQ-CoDel configuration provided more stable UDP delivery and substantially lower measured jitter and average latency, while maintaining a similar aggregate throughput. 

However, the increase in TCP retransmissions and the presence of ICMP packet loss show that the QoS implementation did not improve every measured parameter. The findings support the effectiveness of the implemented policy for the tested UDP traffic profiles, while identifying TCP retransmissions as an issue requiring further investigation.

## 6. Limitations

- All experiments were conducted in a local Docker-based proof-of-concept environment on one physical computer.
- The QoS policy was applied to Router1's egress interface `eth1`; conclusions apply to traffic travelling from the Client LAN to the Server LAN through this interface.
- ICMP traffic was not explicitly classified and used the default Bulk class.
- Ping ran for approximately 70 seconds, while iperf3 ran for 65 seconds; the measurement windows were therefore not identical.
- The available queue-counter snapshots do not align exactly with the iperf3 test boundaries and cannot establish the cause of TCP retransmissions.
