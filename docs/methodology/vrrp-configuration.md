## Keepalived configuration

Keepalived was implemented on Router1 and Router3 to provide high availability through the Virtual Router Redundancy Protocol (VRRP). 

Router1 operates as the MASTER router with priority 150, while Router3 acts as the BACKUP router with priority 100. 

Two synchronized VRRP instances manage the client-facing virtual IP (192.168.10.250) and the transit virtual IP (10.0.0.5), ensuring that both addresses move to Router3 if Router1 becomes unavailable.

### Validate Keepalived configuration
```bash
docker exec router1 keepalived --config-test -f /etc/keepalived/keepalived.conf
docker exec router3 keepalived --config-test -f /etc/keepalived/keepalived.conf
```

### Transfer local changes to WSL
```bash
cp network/keepalived/router1.conf /home/nikita/keepalived-config/router1.conf
cp network/keepalived/router3.conf /home/nikita/keepalived-config/router3.conf
```

### Start Keepalived deamon
```bash
docker exec -d router1 keepalived --log-console
docker exec -d router3 keepalived --log-console
```

### Kill Keepalived deamon
```bash
docker exec router1 killall keepalived
```

### VIP address validation
```bash
docker exec router1 ip -br addr
docker exec router2 ip -br addr
docker exec router3 ip -br addr
```


## VRRP Failover Verification

Five VRRP failover tests were conducted, progressing from process-level failure checks to full Router1 container failure under concurrent application traffic.

| Test | Failure scenario / focus | Main result |
|---|---|---|
| Test 1 | Keepalived process failure on Router1; verify Router3 takeover and ICMP reachability | Process-level failover observed; 60/60 ICMP replies received in the recorded test |
| Test 2 | Keepalived process failure while Real-time UDP, Interactive UDP and Bulk TCP traffic were active | Router3 took over; Real-time UDP receiver reported 0% loss in the recorded stream; ping log had no final summary |
| Test 3 | Full Router1 container failure with concurrent traffic | Inconclusive as a complete traffic-continuity test: ICMP replies were observed, but iperf3 receiver statistics were unavailable and control-channel errors were recorded |
| Test 4 | Full Router1 container failure; bidirectional ICMP connectivity | Connectivity recovered in both directions; observed gap between the last successful and first post-recovery reply was approximately 3.48 seconds |
| Test 5 | Full Router1 container failure under simultaneous Real-time UDP, Interactive UDP and Bulk TCP traffic | All three iperf3 tests completed; bidirectional ICMP recovered after an observed gap of approximately 3.5 seconds; packet loss and queue drops were recorded |

Each test results are documented in `measurements/vrrp-failover-tests/`.