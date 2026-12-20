# Q2 Test 1 — Results

**Date:** 20 December 2026  
**QoS profile:** HTB 20 Mbit/s; Real-time 2 Mbit/s, Interactive 5 Mbit/s, Bulk 13 Mbit/s; FQ-CoDel on all classes.  
**Traffic:** three concurrent client-to-server streams, 65 s measurement period (5 s warm-up).

## Traffic results

| Class / stream | Receiver throughput | Packet loss | Jitter | Other metrics |
|---|---:|---:|---:|---|
| Real-time (UDP) | 1.944 Mbit/s | 2.825% (317/11,223) | 0.485 ms | — |
| Interactive (UDP) | 4.861 Mbit/s | 2.791% (783/28,059) | 0.143 ms | 0 out-of-order packets |
| Bulk (TCP) | 12.550 Mbit/s | — | — | 2,823 retransmissions; mean RTT 8.870 ms |

**Combined receiver throughput:** 19.355 Mbit/s.

## Comparison with Q1 Test A

| Metric | Q1 Test A | Q2 Test 1 | Change |
|---|---:|---:|---:|
| Real-time UDP throughput | 2.000 Mbit/s | 1.944 Mbit/s | −2.81% |
| Real-time UDP loss | 0% | 2.825% | Increased |
| Real-time UDP jitter | 0.0107 ms | 0.4851 ms | ~45.4× higher |
| Interactive UDP throughput | 5.000 Mbit/s | 4.861 Mbit/s | −2.79% |
| Interactive UDP loss | 0% | 2.791% | Increased |
| Interactive UDP jitter | 0.0241 ms | 0.1426 ms | ~5.9× higher |
| Bulk TCP throughput | 12.356 Mbit/s | 12.550 Mbit/s | +1.57% |
| Bulk TCP retransmissions | 2,966 | 2,823 | −4.82% |
| Bulk TCP mean RTT | 10.072 ms | 8.870 ms | −11.93% |

Aggregate receiver throughput was effectively unchanged: 19.355 Mbit/s in Q2 versus 19.356 Mbit/s in Q1 Test A.

## Network counters and ping

- HTB class-level drops: **0** in all three classes.
- FQ-CoDel leaf-queue drops during the counter-collection window: Real-time **331**, Interactive **829**, Bulk **835** (1,995 total).
- ICMP was not explicitly classified and therefore used the default Bulk class.
- Ping: **350/350 received**, 0% loss; average RTT **1.570 ms** (min 0.059 ms, max 4.843 ms). 
- The ping run continued for approximately 6–8 seconds after the iperf3 streams ended, so its average includes a short unloaded interval.

## Conclusions

1. Q2 maintained essentially the same aggregate throughput as Q1 Test A, with a small improvement in Bulk TCP throughput, retransmissions and mean RTT.
2. Real-time and Interactive UDP performance degraded substantially: both streams experienced approximately 2.8% packet loss, and jitter increased in both classes.
3. The counters show FQ-CoDel drops in all three queues, while HTB class-level drops remained zero. 
4. Real-time and Interactive HTB rates (2 and 5 Mbit/s) exactly matched the UDP application target rates, leaving no explicit margin for protocol overhead.
