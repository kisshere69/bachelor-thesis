# Q3 Test 1 — Results

**Date:** 20 December 2026  
**QoS profile:** HTB 20 Mbit/s; Real-time 3 Mbit/s (`prio 0`), Interactive 7 Mbit/s (`prio 1`), Bulk 10 Mbit/s (`prio 2`); FQ-CoDel on all classes.  
**Traffic:** three concurrent client-to-server streams, 65 s measurement period (5 s warm-up).

## Traffic results

| Class / stream | Receiver throughput | Packet loss | Jitter | Other metrics |
|---|---:|---:|---:|---|
| Real-time (UDP) | 2.000 Mbit/s | 0% (0/11,222) | 0.0185 ms | — |
| Interactive (UDP) | 5.000 Mbit/s | 0% (0/28,056) | 0.0066 ms | 0 out-of-order packets |
| Bulk (TCP) | 12.373 Mbit/s | — | — | 2,825 retransmissions; mean RTT 9.629 ms |

**Combined receiver throughput:** 19.373 Mbit/s.

## Comparison with Q2 Test 1

| Metric | Q2 Test 1 | Q3 Test 1 | Change |
|---|---:|---:|---:|
| Real-time UDP throughput | 1.944 Mbit/s | 2.000 Mbit/s | +2.88% |
| Real-time UDP loss | 2.825% | 0% | No loss recorded |
| Real-time UDP jitter | 0.485 ms | 0.0185 ms | ~96.2% lower |
| Interactive UDP throughput | 4.861 Mbit/s | 5.000 Mbit/s | +2.85% |
| Interactive UDP loss | 2.791% | 0% | No loss recorded |
| Interactive UDP jitter | 0.143 ms | 0.0066 ms | ~95.4% lower |
| Bulk TCP throughput | 12.550 Mbit/s | 12.373 Mbit/s | −1.41% |
| Bulk TCP retransmissions | 2,823 | 2,825 | +2 retransmissions |
| Bulk TCP mean RTT | 8.870 ms | 9.629 ms | +8.56% |

Aggregate receiver throughput remained effectively unchanged: 19.373 Mbit/s in Q3 versus 19.355 Mbit/s in Q2 Test 1 (+0.09%).

## Network counters and ping

- HTB class-level drops: **0** in all three classes.
- FQ-CoDel leaf-queue drops: Real-time **0**, Interactive **0**, Bulk **681** (681 total). The root HTB qdisc also reports 681 drops; this is the same aggregate count and must not be added again.
- Compared with Q2 Test 1, total FQ-CoDel drops decreased from **1,995 to 681** (approximately **65.9% lower**). In Q2, drops were recorded in all three classes; in Q3 Test 1, all recorded leaf-queue drops were in Bulk.
- All HTB classes and FQ-CoDel queues had zero backlog when the counters were collected.
- ICMP was not explicitly classified and therefore used the default Bulk class.
- Ping: **350/350 received**, 0% loss; average RTT **2.396 ms** (min 0.048 ms, max 7.289 ms, mdev 1.575 ms).
- The ping run lasted 70.244 s, approximately 5 s longer than the 65 s iperf3 measurement interval. Its average RTT may therefore include a short period after the measured traffic interval.

## Conclusions

1. Q3 achieved the configured target throughput for both UDP streams, with **0% packet loss** in Real-time and Interactive. Their jitter values were substantially lower than in Q2 Test 1.
2. Bulk TCP throughput decreased slightly by 1.41% compared with Q2 Test 1, while retransmissions remained almost unchanged (+2). The measured mean TCP RTT increased by 8.56%.
3. Aggregate receiver throughput remained effectively unchanged at approximately 19.37 Mbit/s. FQ-CoDel drops decreased by approximately 65.9% and were recorded only in the Bulk leaf queue; HTB class-level drops remained zero.
4. Ping completed without packet loss, but ICMP used the default Bulk class. Therefore, the ping result is not direct evidence of Real-time prioritisation.
5. The first Q3 run indicates a promising balance between UDP quality and Bulk throughput. However, one run is not sufficient to establish reproducibility or select Q3 as the best QoS profile; the same test must be repeated.
