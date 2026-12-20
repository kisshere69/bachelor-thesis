# Q2 Test 2 — Results

**Date:** 20 December 2026  
**QoS profile:** HTB 20 Mbit/s; Real-time 2 Mbit/s, Interactive 5 Mbit/s, Bulk 13 Mbit/s; FQ-CoDel on all classes.  
**Traffic:** three concurrent client-to-server streams, 65 s measurement period (5 s warm-up).

## Traffic results

| Class / stream | Receiver throughput | Packet loss | Jitter | Other metrics |
|---|---:|---:|---:|---|
| Real-time (UDP) | 1.944 Mbit/s | 2.825% (317/11,223) | 0.488 ms | 0 out-of-order packets |
| Interactive (UDP) | 4.861 Mbit/s | 2.784% (781/28,059) | 0.066 ms | 0 out-of-order packets |
| Bulk (TCP) | 12.534 Mbit/s | — | — | 2,756 retransmissions; mean RTT 8.660 ms |

**Combined receiver throughput:** 19.339 Mbit/s.

## Comparison with Q2 Test 1

| Metric | Q2 Test 1 | Q2 Test 2 | Change |
|---|---:|---:|---:|
| Real-time UDP throughput | 1.944 Mbit/s | 1.944 Mbit/s | Essentially unchanged |
| Real-time UDP loss | 2.825% | 2.825% | Essentially unchanged |
| Real-time UDP jitter | 0.4851 ms | 0.4876 ms | +0.51% |
| Interactive UDP throughput | 4.861 Mbit/s | 4.861 Mbit/s | Essentially unchanged |
| Interactive UDP loss | 2.791% | 2.784% | −0.007 percentage points |
| Interactive UDP jitter | 0.1426 ms | 0.0663 ms | −53.5% |
| Bulk TCP throughput | 12.550 Mbit/s | 12.534 Mbit/s | −0.13% |
| Bulk TCP retransmissions | 2,823 | 2,756 | −2.37% |
| Bulk TCP mean RTT | 8.870 ms | 8.660 ms | −2.37% |

Combined receiver throughput changed only slightly: 19.339 Mbit/s in Q2 Test 2 versus 19.355 Mbit/s in Q2 Test 1 (−0.08%).

## Network counters and ping

- HTB class-level drops: **0** in all three classes.
- HTB overlimits: Real-time **0**, Interactive **1**, Bulk **20,300**; root HTB class **248**.
- FQ-CoDel leaf-queue drops: Real-time **331**, Interactive **829**, Bulk **850** (**2,010 total**). The corresponding total in Q2 Test 1 was 1,995.
- ICMP was not explicitly classified and therefore used the default Bulk class.
- Ping: **350/350 received**, 0% loss; average RTT **1.532 ms** (min 0.065 ms, max 4.947 ms, mdev 1.139 ms).


## Conclusions

1. All three traffic streams were classified into their intended HTB classes. 
2. Aggregate receiver throughput remained effectively unchanged from Q2 Test 1 at approximately 19.34 Mbit/s.
3. Real-time and Interactive UDP packet loss remained close to 2.8%. 
4. Interactive jitter improved by approximately 53.5%, while Real-time jitter increased slightly.
5. FQ-CoDel registered 2,010 leaf-queue drops, compared with 1,995 in Q2 Test 1, while HTB class-level drops remained zero. 
6. Bulk TCP throughput, retransmissions and mean RTT improved slightly compared with Q2 Test 1.
7. Ping showed 0% packet loss and a 1.532 ms average RTT. However, ICMP used the default Bulk class.
8. The Real-time and Interactive HTB rates (2 and 5 Mbit/s) exactly matched their UDP application target rates.