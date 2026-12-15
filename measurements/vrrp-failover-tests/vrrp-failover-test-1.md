# VRRP Failover Test 1 — Primary Router Process Failure

**Date:** 15 December 2026  
**Status:** Passed  
**Scenario:** Router1 (primary) stops running Keepalived; Router3 (backup) takes over the virtual gateway IP.

## 1. Objective

Verify that the VRRP configuration provides gateway redundancy when the Keepalived process on the primary router (Router1) is stopped. Confirm that Router3 becomes MASTER, acquires the virtual IP address, and continues forwarding traffic between Client1 and the server.

## 2. Test setup

- Primary router: Router1
- Backup router: Router3
- VRRP virtual router ID: `51`
- Virtual IP address: `192.168.10.250/24`
- Client: Client1 (`192.168.10.11`)
- Destination server: `192.168.20.10`
- Client1 default gateway: `192.168.10.250`
- Test duration: 60 ping packets, approximately 60 seconds

## 3. Test procedure

Start a finite ICMP test from Client1 to the server:

```bash
docker exec client1 ping -c 60 -i 1 192.168.20.10
```

While the ping test is running, stop the Keepalived process on Router1:

```bash
docker exec router1 killall keepalived
```

Verify that Router3 has acquired the virtual IP address:

```bash
docker exec router3 ip -br addr
```

Observed Router3 interface state:

```text
lo               UNKNOWN        127.0.0.1/8 ::1/128
eth0@if8         UP             192.168.10.253/24 192.168.10.250/24
eth1@if11        UP             10.0.0.4/29
```

The virtual IP `192.168.10.250/24` was present on Router3's `eth0` interface.

## 4. Results

| Metric | Result |
|---|---:|
| Packets transmitted | 60 |
| Packets received | 60 |
| Packet loss | **0%** |
| Minimum RTT | 0.095 ms |
| Average RTT | 0.116 ms |
| Maximum RTT | 0.331 ms |
| RTT standard deviation (mdev) | 0.031 ms |
| Test duration | 60,400 ms |

Ping summary:

```text
60 packets transmitted, 60 received, 0% packet loss, time 60400ms
rtt min/avg/max/mdev = 0.095/0.116/0.331/0.031 ms
```

## 5. Conclusion

The test was successful. After the Keepalived process on Router1 was stopped, Router3 acquired the VRRP virtual IP address `192.168.10.250` and assumed the active gateway role.

Client1 maintained end-to-end ICMP connectivity to the server throughout the 60-packet measurement. No packet loss was observed. The measured average round-trip time was 0.116 ms.

This test demonstrates successful **VRRP process-level failover** in the local Docker-based network topology. It does not, by itself, demonstrate failover after a complete router-container or host failure. It also does not verify QoS policy continuity: the HTB QoS configuration is currently applied on Router1 and has not been demonstrated on Router3.

## 6. Test scope and limitations

- Failure condition tested: Keepalived process stopped on Router1 using `killall`.
- Failover condition verified: Router3 acquired the virtual IP address.
- Connectivity verified: ICMP from Client1 to `192.168.20.10`.
- Not covered: full Router1 container failure, host failure, failback to Router1, and QoS continuity after failover.
