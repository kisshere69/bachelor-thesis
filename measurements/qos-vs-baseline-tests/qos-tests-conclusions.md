# QoS Tests A and B — Experimental Results and Conclusions

## 1. Purpose

The QoS experiments evaluate the behaviour of the implemented QoS policies and assess the consistency of the results.

| Traffic type | Source | Protocol | Offered load | Destination port | HTB class |
|---|---|---|---:|---:|---|
| Real-time | Client1 (`192.168.10.11`) | UDP | 2 Mbit/s | 5201 | `1:10` |
| Interactive | Client2 (`192.168.10.12`) | UDP | 5 Mbit/s | 5202 | `1:20` |
| Bulk | Client3 (`192.168.10.13`) | TCP | Maximum available | 5203 | `1:30` |

The QoS policy was configured on Router1, interface `eth1`, using HTB with a root rate of 20 Mbit/s. The configured class rates were:

| HTB class | Traffic type | Rate | Ceil |
|---|---|---:|---:|
| `1:10` | Real-time | 5 Mbit/s | 20 Mbit/s |
| `1:20` | Interactive | 10 Mbit/s | 20 Mbit/s |
| `1:30` | Bulk | 5 Mbit/s | 20 Mbit/s |

- Each class used FQ-CoDel as its queue discipline. 
- Since the `ceil` value of each child class was 20 Mbit/s, a class could borrow unused bandwidth from other classes.
- Each iperf3 test ran for 65 seconds, with the first 5 seconds omitted from the reported statistics. 
- All three streams were executed concurrently. 
- ICMP measurements were also collected between Client1 and the Server.

## 2. QoS Test A — experimental results

### 2.1. iperf3 results

| Metric | Real-time UDP | Interactive UDP | Bulk TCP |
|---|---:|---:|---:|
| Offered bitrate | 2.000 Mbit/s | 5.000 Mbit/s | Maximum available |
| Sender bitrate | 1.999930 Mbit/s | 5.000070 Mbit/s | 12.357046 Mbit/s |
| Receiver bitrate | 1.999740 Mbit/s | 5.000010 Mbit/s | 12.356302 Mbit/s |
| Received data | 16,249,456 bytes | 40,625,088 bytes | 100,401,152 bytes |
| Packet loss | 0% (0 packets) | 0% (0 packets) | N/A |
| Receiver jitter | 0.010695 ms | 0.024109 ms | N/A |
| Out-of-order packets | 0 | 0 | N/A |
| TCP retransmissions | N/A | N/A | 2,966 |
| TCP mean RTT | N/A | N/A | 10.072 ms |

- The combined receiver throughput was approximately **19.356 Mbit/s**.
- Both UDP streams achieved their configured bitrate with no packet loss. 
- The measured jitter was very low for both streams.
- The Bulk TCP stream achieved approximately **12.356 Mbit/s**.
- The Bulk TCP stream recorded **2,966** TCP retransmissions.

### 2.2. ICMP results

| Metric | Result |
|---|---:|
| Packets transmitted | 350 |
| Packets received | 348 |
| Packet loss | 0.571% (2 packets) |
| Minimum RTT | 0.060 ms |
| Average RTT | 2.675 ms |
| Maximum RTT | 8.253 ms |
| RTT standard deviation (`mdev`) | 1.841 ms |

- Two ICMP replies were missing. 
- ICMP traffic was not assigned a dedicated filter or HTB class. 
- Unmatched traffic was placed in the default Bulk class (`1:30`). 

## 3. QoS Test B — experimental results

### 3.1. iperf3 results

| Metric | Real-time UDP | Interactive UDP | Bulk TCP |
|---|---:|---:|---:|
| Offered bitrate | 2.000 Mbit/s | 5.000 Mbit/s | Maximum available |
| Sender bitrate | 1.999930 Mbit/s | 5.000003 Mbit/s | 12.324765 Mbit/s |
| Receiver bitrate | 1.999915 Mbit/s | 4.999987 Mbit/s | 12.340841 Mbit/s |
| Received data | 16,249,456 bytes | 40,625,088 bytes | 100,270,080 bytes |
| Packet loss | 0% (0 packets) | 0% (0 packets) | N/A |
| Receiver jitter | 0.008518 ms | 0.006984 ms | N/A |
| Out-of-order packets | 0 | 0 | N/A |
| TCP retransmissions | N/A | N/A | 2,920 |
| TCP mean RTT | N/A | N/A | 9.803 ms |

- The combined receiver throughput was approximately **19.341 Mbit/s**.
- Both UDP streams achieved their configured bitrate without packet loss. 
- Jitter remained very low. 
- The Bulk TCP stream achieved approximately **12.341 Mbit/s** and recorded **2,920** retransmissions.
- The HTB and FQ-CoDel counters showed increases.
- The Real-time and Interactive classes recorded no increase in FQ-CoDel drops.
- The Bulk FQ-CoDel queue recorded an increase of 690 drops between the before and after snapshots of counters. 
- The HTB class-level drop counters remained at zero.

ICMP traffic was assigned to the default Bulk class. Consequently, the 690 drops cannot be attributed exclusively to the TCP stream or directly identified as the cause of TCP retransmissions.

### 3.2. ICMP results

| Metric | Result |
|---|---:|
| Packets transmitted | 350 |
| Packets received | 345 |
| Packet loss | 1.429% (5 packets) |
| Minimum RTT | 0.067 ms |
| Average RTT | 2.371 ms |
| Maximum RTT | 9.325 ms |
| RTT standard deviation (`mdev`) | 1.752 ms |

- Five ICMP replies were missing. 
- The average RTT was slightly lower than in Test A, but packet loss was higher. 
- The maximum RTT was also slightly higher.
- ICMP traffic was not explicitly classified and was handled by the default Bulk class (`1:30`).

## 4. Comparison of QoS Tests A and B

### 4.1. iperf3 comparison

| Metric | QoS Test A | QoS Test B |
|---|---:|---:|
| Real-time UDP receiver bitrate | 1.999740 Mbit/s | 1.999915 Mbit/s |
| Real-time UDP packet loss | 0% | 0% |
| Real-time UDP jitter | 0.010695 ms | 0.008518 ms |
| Interactive UDP receiver bitrate | 5.000010 Mbit/s | 4.999987 Mbit/s |
| Interactive UDP packet loss | 0% | 0% |
| Interactive UDP jitter | 0.024109 ms | 0.006984 ms |
| Bulk TCP receiver bitrate | 12.356302 Mbit/s | 12.340841 Mbit/s |
| Bulk TCP retransmissions | 2,966 | 2,920 |
| Bulk TCP mean RTT | 10.072 ms | 9.803 ms |
| Combined receiver throughput | 19.356052 Mbit/s | 19.340743 Mbit/s |

The two runs produced highly consistent throughput results. The combined receiver throughput differed by approximately 0.08%, indicating that the overall performance was reproducible under the tested conditions.

### 4.2. ICMP comparison

| Metric | QoS Test A | QoS Test B |
|---|---:|---:|
| Packets transmitted | 350 | 350 |
| Packets received | 348 | 345 |
| Packet loss | 0.571% | 1.429% |
| Minimum RTT | 0.060 ms | 0.067 ms |
| Average RTT | 2.675 ms | 2.371 ms |
| Maximum RTT | 8.253 ms | 9.325 ms |
| RTT standard deviation (`mdev`) | 1.841 ms | 1.752 ms |

Test B recorded a lower average RTT, but it also had more missing ICMP replies and a slightly higher maximum RTT. 

The ping measurements lasted approximately 70 seconds, while the iperf3 streams ran for 65 seconds. Some ICMP probes may therefore have occurred outside the period of simultaneous traffic transmission. This should be considered when interpreting the results.

### 4.3. Overall consistency

The comparison shows that QoS Test A and QoS Test B produced very similar results:

- Both UDP streams consistently achieved their offered bitrates.
- Neither UDP stream recorded packet loss in either test.
- UDP jitter remained very low in both runs and was slightly lower in Test B.
- Bulk TCP throughput was practically unchanged.
- TCP retransmissions and mean RTT were slightly lower in Test B.
- ICMP average RTT was lower in Test B, while ICMP packet loss was higher.

The differences between the two runs are relatively small. Overall, the results indicate that the implemented QoS policy behaved consistently across the two test executions.


## 5. Overall conclusions

1. In both tests, the Real-time and Interactive UDP streams achieved their offered bitrates of 2 Mbit/s and 5 Mbit/s, respectively, with no recorded packet loss.

2. Both UDP streams demonstrated very low jitter. Real-time jitter was 0.010695 ms in Test A and 0.008518 ms in Test B. Interactive jitter was 0.024109 ms in Test A and 0.006984 ms in Test B.

3. The repeated tests produced consistent throughput. Combined receiver throughput was 19.356052 Mbit/s in Test A and 19.340743 Mbit/s in Test B. The difference was approximately 0.08%, indicating a high degree of consistency between the two runs.

4. The Bulk class was not restricted to a strict 5 Mbit/s throughput limit. Its configured `rate` was 5 Mbit/s, while its `ceil` was 20 Mbit/s. The class could therefore borrow unused bandwidth, which explains the measured Bulk TCP throughput of approximately 12.3 Mbit/s.

5. QoS Test A and QoS Test B confirm the repeatability of the implemented policy within the laboratory scenario. The results show that HTB traffic classification combined with FQ-CoDel maintained the configured UDP rates and very low jitter while Bulk TCP traffic was transmitted concurrently.
6. The experiment does not demonstrate an improvement in every network metric and does not establish the cause of the increased TCP retransmissions.