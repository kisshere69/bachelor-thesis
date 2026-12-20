# Q3 Test 2 — Results

**Date:** 20 December 2026  
**QoS profile:** HTB 20 Mbit/s; Real-time 3 Mbit/s (`prio 0`), Interactive 7 Mbit/s (`prio 1`), Bulk 10 Mbit/s (`prio 2`); FQ-CoDel on all classes.  
**Traffic:** three concurrent client-to-server streams, 65 s measurement period (5 s warm-up).

## Traffic results

| Class / stream | Receiver throughput | Packet loss | Jitter | Other metrics |
|---|---:|---:|---:|---|
| Real-time (UDP) | 2.000 Mbit/s | 0% (0/11,222) | 0.0076 ms | — |
| Interactive (UDP) | 5.000 Mbit/s | 0% (0/28,056) | 0.0077 ms | 0 out-of-order packets |
| Bulk (TCP) | 12.228 Mbit/s | — | — | 2,938 retransmissions; mean RTT 9.976 ms |

**Combined receiver throughput:** 19.228 Mbit/s.

## Comparison with Q2 Test 1

| Metric | Q2 Test 1 | Q3 Test 2 | Change |
|---|---:|---:|---:|
| Real-time UDP throughput | 1.944 Mbit/s | 2.000 Mbit/s | +2.88% |
| Real-time UDP loss | 2.825% | 0% | No loss recorded |
| Real-time UDP jitter | 0.485 ms | 0.0076 ms | ~98.4% lower |
| Interactive UDP throughput | 4.861 Mbit/s | 5.000 Mbit/s | +2.86% |
| Interactive UDP loss | 2.791% | 0% | No loss recorded |
| Interactive UDP jitter | 0.143 ms | 0.0077 ms | ~94.6% lower |
| Bulk TCP throughput | 12.550 Mbit/s | 12.228 Mbit/s | −2.57% |
| Bulk TCP retransmissions | 2,823 | 2,938 | +115 retransmissions (+4.07%) |
| Bulk TCP mean RTT | 8.870 ms | 9.976 ms | +12.47% |

Aggregate receiver throughput was 19.228 Mbit/s in Q3 Test 2 versus 19.355 Mbit/s in Q2 Test 1 (−0.66%).

## Repeatability: Q3 Test 2 vs Q3 Test 1

| Metric | Q3 Test 1 | Q3 Test 2 | Change |
|---|---:|---:|---:|
| Real-time UDP throughput | 2.000 Mbit/s | 2.000 Mbit/s | Effectively unchanged |
| Real-time UDP jitter | 0.0185 ms | 0.0076 ms | ~58.8% lower |
| Interactive UDP throughput | 5.000 Mbit/s | 5.000 Mbit/s | Effectively unchanged |
| Interactive UDP jitter | 0.0066 ms | 0.0077 ms | +16.1% (about 0.0011 ms) |
| Bulk TCP throughput | 12.373 Mbit/s | 12.228 Mbit/s | −1.17% |
| Bulk TCP retransmissions | 2,825 | 2,938 | +113 retransmissions (+4.00%) |
| Bulk TCP mean RTT | 9.629 ms | 9.976 ms | +3.60% |
| Aggregate receiver throughput | 19.373 Mbit/s | 19.228 Mbit/s | −0.75% |

The two Q3 runs produced nearly identical UDP throughputs and very similar aggregate throughput. UDP packet loss remained at 0% in both runs. 

Jitter changed slightly between runs, but remained below 0.01 ms in the second run for both UDP streams. 

Bulk TCP throughput and latency-related metrics showed modest variation.

## Network counters and ping

- `tc -s` counters were not captured for Q3 Test 2. Therefore, this run does not provide evidence about HTB class-level drops, FQ-CoDel drops, overlimits, or queue backlog. Counter values from Q3 Test 1 are not reused for this run.
- ICMP was not explicitly classified and therefore used the default Bulk class.
- Ping: **350/350 received**, 0% loss; average RTT **2.426 ms** (min 0.058 ms, max 9.693 ms, mdev 1.754 ms).
- The ping run lasted 70.248 s, approximately 5.25 s longer than the 65 s iperf3 measurement interval. Its average RTT may therefore include a short period after the measured traffic interval.

## Conclusions

1. Q3 again achieved the configured target throughput for both UDP streams, with **0% packet loss** in Real-time and Interactive. The second run therefore confirms the first run's end-to-end UDP results under the same test conditions.
2. Bulk TCP delivered 12.228 Mbit/s. Compared with Q2 Test 1, throughput was 2.57% lower, retransmissions increased by 115, and mean RTT increased by 12.47%. This indicates a modest Bulk performance trade-off alongside the improved UDP results.
3. Aggregate receiver throughput remained close to the first Q3 run: 19.228 Mbit/s versus 19.373 Mbit/s (−0.75%). The close results across two runs support the repeatability of the observed throughput, although two runs are not sufficient to establish broad statistical reliability.
4. Ping completed without packet loss, with an average RTT of 2.426 ms. However, ICMP used the default Bulk class; therefore, the ping result is not direct evidence of Real-time prioritisation.
5. The second Q3 run supports Q3 as a promising balance between UDP quality and Bulk throughput. However, because `tc -s` counters were not collected for this run, no conclusion can be drawn about its per-class queue drops or HTB/FQ-CoDel counter behaviour. Additional repeated tests and corresponding counter snapshots would be needed before selecting Q3 as the best QoS profile.
