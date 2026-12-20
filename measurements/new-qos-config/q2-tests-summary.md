# Q2 Tests — QoS Profile Results and Conclusions

**Date:** 20 December 2026  
**Profile:** HTB 20 Mbit/s with Real-time 2 Mbit/s, Interactive 5 Mbit/s and Bulk 13 Mbit/s; FQ-CoDel attached to all three classes.  
**Execution:** `./routers/apply-qos-profile.sh 2mbit 5mbit 13mbit fq_codel`  
**Deployment:** The script applies the profile to `eth1` on `router1` and `router3`.  
**Traffic scenario:** Three concurrent client-to-server streams: each iperf3 run lasted 65 seconds overall, with the initial 5-second warm-up.

## Applied QoS profile

| Element | Configuration |
|---|---|
| Root qdisc | HTB, `default 30` |
| Root class | `1:1`, 20 Mbit/s rate and ceiling |
| Real-time class | `1:10`, 2 Mbit/s rate, 20 Mbit/s ceiling, priority 0 |
| Interactive class | `1:20`, 5 Mbit/s rate, 20 Mbit/s ceiling, priority 1 |
| Bulk class | `1:30`, 13 Mbit/s rate, 20 Mbit/s ceiling, priority 2 |
| Queue discipline | FQ-CoDel on each child class |
| Classification | UDP 5201 → Real-time; UDP 5202 → Interactive; TCP 5203 → Bulk |
| Unmatched traffic | Default class `1:30` (Bulk) |



## Traffic results

| Class / stream | Q2 Test 1 | Q2 Test 2 | Difference between tests |
|---|---:|---:|---:|
| Real-time UDP receiver throughput | 1.944 Mbit/s | 1.944 Mbit/s | Essentially unchanged |
| Real-time UDP packet loss | 2.825%  | 2.825%  | Unchanged |
| Real-time UDP jitter | 0.4851 ms | 0.4876 ms | +0.51% |
| Interactive UDP receiver throughput | 4.861 Mbit/s | 4.861 Mbit/s | Essentially unchanged |
| Interactive UDP packet loss | 2.791%  | 2.784%  | −0.007 % |
| Interactive UDP jitter | 0.1426 ms | 0.0663 ms | −53.5% |
| Bulk TCP receiver throughput | 12.550 Mbit/s | 12.534 Mbit/s | −0.13% |
| Bulk TCP retransmissions | 2,823 | 2,756 | −2.37% |
| Bulk TCP mean RTT | 8.870 ms | 8.660 ms | −2.37% |

**Combined receiver throughput:** 19.355 Mbit/s in Test 1 and 19.339 Mbit/s in Test 2. 

## HTB and FQ-CoDel counters

| Counter | Q2 Test 1 | Q2 Test 2 |
|---|---:|---:|
| HTB class-level drops — Real-time | 0 | 0 |
| HTB class-level drops — Interactive | 0 | 0 |
| HTB class-level drops — Bulk | 0 | 0 |
| FQ-CoDel drops — Real-time | 331 | 331 |
| FQ-CoDel drops — Interactive | 829 | 829 |
| FQ-CoDel drops — Bulk | 835 | 850 |
| **Total FQ-CoDel leaf-queue drops** | **1,995** | **2,010** |

- For Test 2, HTB also recorded 248 root overlimits, 0 in the Real-time class, 1 in Interactive and 20,300 in Bulk.
- The class-level drop counters remained at zero, while FQ-CoDel recorded drops in every child queue. 
- The increase from Test 1 to Test 2 was 15 packets, entirely in the Bulk queue. 
- The UDP packet-loss results are consistent across both runs and remain close to 2.8% in each UDP class.

## ICMP ping results

| Metric | Q2 Test 1 | Q2 Test 2 |
|---|---:|---:|
| Packets received | 350/350 | 350/350 |
| Packet loss | 0% | 0% |
| Average RTT | 1.570 ms | 1.532 ms |
| Minimum RTT | 0.059 ms | 0.065 ms |
| Maximum RTT | 4.843 ms | 4.947 ms |

- In Test 2, ping started approximately 3 seconds after the iperf3 streams and continued for about 6–8 seconds after they ended
- The Test 1 summary also records a 6–8-second unloaded tail. 
- The ping averages therefore include a short unloaded interval and do not independently measure Real-time-class latency.

## Conclusions

1. The three iperf3 streams were assigned to the intended HTB classes by their protocol and destination ports. 
2. Combined receiver throughput changed by only about 0.08%, and per-class throughput was unchanged. 
3. Bulk TCP throughput, retransmissions and mean RTT remained similar between runs.
4. Real-time packets loss remained at approximately 2.825% in both tests, while Interactive packets loss remained at approximately 2.8%. 
5. Repeating the test did not materially reduce packet losses.
6. Real-time jitter was unchanged at approximately 0.486 ms. Interactive jitter was lower in Test 2.
7. Total leaf-queue drops were 1,995 in Test 1 and 2,010 in Test 2. 
8. HTB class-level drops remained zero. 
9. Bulk overlimits in Test 2 indicate that HTB was enforcing the configured rate hierarchy.


## Overall assessment

Both UDP streams experienced approximately the same packet-loss ratio (around 2.8%), despite the Real-time stream being assigned the highest HTB scheduling priority (`prio 0`).

The Real-time stream recorded approximately 7.4 times higher jitter than the Interactive stream (0.488 ms compared to 0.066 ms). However, both absolute jitter values remained relatively low. Nevertheless, the measurements did not demonstrate a clear performance advantage for the higher-priority Real-time traffic.

FQ-CoDel recorded 2,010 dropped packets across the three traffic classes. This confirms that the queue management mechanism was actively handling congestion, but does not demonstrate that the required QoS objectives were achieved.

ICMP testing recorded 0% packet loss and an average RTT of 1.532 ms. However, ICMP traffic was assigned to the default Bulk class.