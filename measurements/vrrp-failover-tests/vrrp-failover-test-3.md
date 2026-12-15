# Test 3 — Router1 Container Failure and VRRP Failover

**Date:** 15 December 2026  
**Primary router:** Router1  
**Standby router:** Router3  
**VIP:** `192.168.10.250`  
**Destination:** Server `192.168.20.10`

## 1. Objective

Evaluate client-to-server connectivity and active traffic behaviour when the primary Router1 container fails and Router3 is expected to take over the virtual IP.

## 2. Evidence reviewed

- `vrrp-test-3-realtime.json`
- `vrrp-test-3-interactive.json`
- `vrrp-test-3-bulk.json`
- `vrrp-test-3-ping.txt`
- `image(20261215-104130).webp`

All three iperf3 JSON files end with:

`unable to send control message - port may not be available, the other side may have stopped running, etc.: Broken pipe`

The JSON records contain client-side sender statistics, but receiver-side results are unavailable. Sender bitrate therefore must not be treated as confirmed end-to-end throughput.

## 3. Traffic configuration

| Class | Client | Protocol | Port | Configured rate |
|---|---|---:|---:|---:|
| Real-time | Client1 | UDP | 5201 | 2 Mbit/s |
| Interactive | Client2 | UDP | 5202 | 5 Mbit/s |
| Bulk | Client3 | TCP | 5203 | Maximum available |

Each iperf3 run was configured for 120 seconds.

## 4. Results

### 4.1 ICMP connectivity

The ping file contains 289 replies across sequence numbers 1–292.

| Metric | Result |
|---|---:|
| First reply | 11:41:28.812 UTC |
| Last reply | 11:42:27.431 UTC |
| Captured observation | Approximately 58.6 seconds |
| Replies received | 289 |
| Missing sequence numbers | 14, 83, 124 |
| Minimum RTT | 0.051 ms |
| Average RTT | 2.381 ms |
| Maximum RTT | 8.46 ms |

There is no final `ping` summary in the file. The RTT values above are calculated from the individual replies present in the log and represent only the captured interval, not a complete 120-second measurement.

**Interpretation:** ICMP reachability to the server is demonstrated during the approximately 58.6-second observation window. Three probes have no corresponding reply in the log. The file does not establish why they are missing or whether they coincide with the Router1 shutdown.

### 4.2 Real-time UDP — port 5201

| Metric | Result |
|---|---:|
| Sender duration | 119.999 s |
| Sender bitrate | 1.99999 Mbit/s |
| Sender bytes | 29,999,664 |
| Sender packets | 20,718 |
| Receiver statistics | Unavailable |
| JSON error | `Broken pipe` |

The sender generated traffic at approximately 2 Mbit/s. The receiver summary reports zero received bytes and the JSON ends with `Broken pipe`.

**Interpretation:** Client-side UDP traffic generation is confirmed, but delivery to the server is not. The sender-side `lost_packets: 0` field is not a verified network packet-loss result in the absence of receiver statistics.

### 4.3 Interactive UDP — port 5202

| Metric | Result |
|---|---:|
| Sender duration | 120.001 s |
| Sender bitrate | 5.00001 Mbit/s |
| Sender bytes | 75,000,608 |
| Sender packets | 51,796 |
| Receiver statistics | Unavailable |
| JSON error | `Broken pipe` |

The sender generated traffic at approximately 5 Mbit/s. Receiver statistics are unavailable and the JSON ends with `Broken pipe`.

**Interpretation:** Client-side traffic generation is confirmed, but successful delivery to the server and end-to-end UDP loss/jitter cannot be established.

### 4.4 Bulk TCP — port 5203

| Metric | Result |
|---|---:|
| Sender duration | 120.000 s |
| Sender bytes | 83,361,792 |
| Average sender bitrate | 5.557 Mbit/s |
| TCP retransmissions | 2,444 |
| Mean sender RTT | 9.191 ms |
| Receiver statistics | 0 bytes / unavailable |
| JSON error | `Broken pipe` |

Per-second sender intervals show throughput falling to **0 bit/s from approximately the 55-second mark onward** and remaining at zero in subsequent recorded intervals.

**Interpretation:** The TCP stream experienced a significant transmission/acknowledgement problem. The client-side record does not identify its cause. It is not sufficient to attribute the interruption conclusively to Router1, VRRP convergence, Router3, or the iperf3 server process.

## 5. Combined interpretation

The supplied evidence supports these findings:

1. ICMP replies from `192.168.20.10` were recorded for approximately 58.6 seconds; three sequence numbers are missing.
2. Both UDP clients generated their configured rates for approximately 120 seconds, but receiver-side statistics are unavailable.
3. The TCP stream recorded 2,444 retransmissions and its sender throughput fell to zero at approximately 55 seconds.
4. All three iperf3 JSON files end with `Broken pipe`; they do not establish successful end-to-end delivery.
5. The measurement files alone do not establish the exact Router1 shutdown time or the exact moment Router3 acquired the VIP. Those events require timestamped command output or explicit interface-state evidence.

## 6. Conclusion

**Test 3 is inconclusive as a complete failover and traffic-continuity test.**

The ping log demonstrates ICMP reachability during the captured observation window. However, the iperf3 files do not demonstrate successful end-to-end delivery: receiver-side statistics are unavailable, all three sessions report `Broken pipe`, and the TCP stream stops transmitting data at approximately the 55-second mark.

The test cannot be classified as a full pass. It also cannot conclusively prove that VRRP failover itself failed, because the supplied measurement files do not provide timestamped evidence of Router3 acquiring the VIP and the exact Router1 shutdown event.

## 7. Limitations and follow-up

For a conclusive repeat, capture:

- `date +%s.%N` immediately before and after `docker stop router1`.
- Router3 interface state showing whether `192.168.10.250/24` was acquired.
- A continuous ping covering the full traffic test, including the final ping summary.
- iperf3 server-side output or receiver statistics for all three ports.
- Router3 HTB counters after the run, with confirmation that counters were reset or recorded immediately before testing.

Also verify that the iperf3 server processes remain running in the server container after Router1 is stopped. This will help distinguish a routing/failover problem from an iperf3 server or control-connection failure.

---

**Evidence boundary:** This report distinguishes client-side traffic generation from confirmed server-side reception. It does not infer receiver throughput, UDP packet-loss percentage, or exact VRRP recovery time where the uploaded files do not provide that evidence.
