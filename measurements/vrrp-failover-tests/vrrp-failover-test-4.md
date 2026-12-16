# VRRP Failover Test 4 — Full Router1 Container Failure

**Date:** 16 December 2026  
**Test type:** Full container failure / VRRP failover  
**Primary router:** Router1  
**Backup router:** Router3  
**Client:** Client1 (`192.168.10.11`)  
**Server:** Server (`192.168.20.10`)

## 1. Objective

Verify that the network maintains bidirectional Layer 3 connectivity when the primary router container (`router1`) is stopped completely, and that Router3 takes over the VRRP virtual IP addresses.

The test uses continuous ICMP traffic in both directions:

- Client1 → Server (`192.168.20.10`)
- Server → Client1 (`192.168.10.11`)

## 2. Initial configuration

Before the failure:

- Router1 operated as the primary VRRP router.
- Router3 operated as the backup VRRP router.
- Client-facing virtual IP: `192.168.10.250/24`.
- Transit virtual IP: `10.0.0.5/29`.
- Client1 used `192.168.10.250` as its default gateway.
- Router2 routed `192.168.10.0/24` through `10.0.0.5`.

Both routers had IP forwarding enabled. HTB QoS was configured on Router3's transit interface (`eth1`).

## 3. Test procedure

Continuous ping was started in both directions and logged to files:

```bash
docker exec client1 ping -D -i 0.2 192.168.20.10 \
  | tee measurements/vrrp-failover-tests/client1-to-server.txt

docker exec server ping -D -i 0.2 192.168.10.11 \
  | tee measurements/vrrp-failover-tests/server-to-client1.txt
```

The primary router container was then stopped:

```text
2026-12-16 09:35:23.259910665  # docker stop router1 started
router1
2026-12-16 09:35:26.720886924  # docker stop router1 completed
```

## 4. Ping results

### 4.1 Client1 → Server

- Successful replies recorded: **305**
- Sequence numbers observed: `1–321`
- Successful replies before the interruption: last reply was sequence **67** at `09:35:26.268128`.
- First successful reply after the interruption: sequence **84** at `09:35:29.752135`.
- Missing/non-successful sequence numbers during the interruption: **68–83** (16 sequence numbers).
- RTT of successful replies:
  - Minimum: **0.041 ms**
  - Average: **0.0709 ms**
  - Maximum: **0.132 ms**

Time between the last successful reply and the first successful reply after recovery: approximately **3.484 seconds**.

### 4.2 Server → Client1

- Successful replies recorded: **305**
- Sequence numbers observed: `1–321`
- Successful replies before the interruption: last reply was sequence **60** at `09:35:26.348208`.
- First successful reply after the interruption: sequence **77** at `09:35:29.828200`.
- Missing/non-successful sequence numbers during the interruption: **61–76** (16 sequence numbers). Sequence 61 returned an explicit ICMP error:
  ```text
  From 10.0.0.2 icmp_seq=61 Destination Net Unreachable
  ```
  Timestamp: `09:35:26.556140`.
- RTT of successful replies:
  - Minimum: **0.041 ms**
  - Average: **0.0686 ms**
  - Maximum: **0.257 ms**

Time between the last successful reply and the first successful reply after recovery: approximately **3.480 seconds**.

### 4.3 Interruption timeline

| Event | Timestamp |
|---|---:|
| `docker stop router1` started | 09:35:23.2599 |
| Last successful Client1 → Server reply | 09:35:26.2681 |
| Last successful Server → Client1 reply | 09:35:26.3482 |
| ICMP Destination Net Unreachable from `10.0.0.2` | 09:35:26.5561 |
| `docker stop router1` completed | 09:35:26.7209 |
| First successful Client1 → Server reply after recovery | 09:35:29.7521 |
| First successful Server → Client1 reply after recovery | 09:35:29.8282 |

The first successful replies returned approximately **3.03–3.11 seconds after the `docker stop` command completed**. The gap between the last successful reply and the first successful reply after recovery was approximately **3.48 seconds** in both directions.

The ping logs were stopped manually and do not contain the standard final `ping` summary. Therefore, the report records the observed reply counts, sequence gaps and RTT samples rather than presenting a final packet-loss percentage.

## 5. Post-failure verification

After Router1 was stopped, the following checks were performed.

### 5.1 VRRP virtual IP addresses on Router3

```text
eth0@if10  UP  192.168.10.253/24  192.168.10.250/24
eth1@if11  UP  10.0.0.4/29        10.0.0.5/29
```

Router3 acquired both virtual IP addresses:

- `192.168.10.250/24` on the client-facing interface `eth0`.
- `10.0.0.5/29` on the transit interface `eth1`.

### 5.2 Router2 route

```text
192.168.10.11 via 10.0.0.5 dev eth0 src 10.0.0.3
```

Router2 continued to route traffic for the client network through the transit VIP. No route change on Router2 was required during failover.

### 5.3 HTB counters on Router3

After the failover, Router3's HTB root class reported:

```text
Sent 1396020 bytes 14588 pkt (dropped 0, overlimits 0 requeues 0)
```

Class counters:

| HTB class | Bytes sent | Packets sent | Drops | Overlimits |
|---|---:|---:|---:|---:|
| Root `1:1` | 1,396,020 | 14,588 | 0 | 0 |
| Real-time `1:10` | 0 | 0 | 0 | 0 |
| Interactive `1:20` | 0 | 0 | 0 | 0 |
| Bulk `1:30` | 1,396,020 | 14,588 | 0 | 0 |

The ICMP packets were classified into the default Bulk class (`1:30`), because the configured filters target the iperf3 traffic ports. These counters confirm that HTB remained present and processed packets on Router3 after failover. They do not demonstrate QoS prioritization under concurrent application traffic.

## 6. Conclusion

**The full-container failover test passed for bidirectional Layer 3 connectivity.**

When the primary Router1 container was stopped:

1. Connectivity was interrupted briefly in both directions.
2. The ping logs show an interruption of approximately **3.48 seconds**, measured from the last successful reply to the first successful reply after recovery.
3. Router3 acquired both VRRP virtual IP addresses.
4. Router2 continued to use the transit VIP `10.0.0.5` as the next hop.
5. Bidirectional ICMP connectivity resumed.
6. HTB remained configured and processed traffic on Router3.

The test demonstrates recovery from a complete failure of the primary router container in this Docker-based laboratory topology. It does not, by itself, establish QoS performance continuity under simultaneous UDP/TCP load, nor does it measure failover under physical host or hardware failure.

## 7. Limitations

- The ping logs were interrupted manually and do not include final standard `ping` summaries.
- The exact instant when Router3 acquired the VIPs was not timestamped independently. The recovery interval is inferred from the ICMP observations; the post-failure address check confirms that Router3 held both VIPs afterward.
- Only ICMP traffic was used for this test. Application-level QoS behavior should be evaluated separately with concurrent iperf3 streams.
- The test covers failure of the Router1 container, not failure of the Docker host or physical network infrastructure.