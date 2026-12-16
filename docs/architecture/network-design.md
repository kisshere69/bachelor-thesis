![alt text](network-design-v2.png)


## Addressing table:
```
----------------------------------------------------------
Node        Interface   IPv4 Address          Connection
----------------------------------------------------------------
Router 1    eth0        192.168.10.254/24     Client LAN
Router 1    eth1        10.0.0.2/29           Transit
Router 2    eth0        10.0.0.3/29           Transit
Router 2    eth1        192.168.20.254/24     Server LAN
Router 3    eth0        192.168.10.253/24     Client LAN
Router 3    eth1        10.0.0.4/29           Transit
Client 1    eth0        192.168.10.11/24      Client LAN
Client 2    eth0        192.168.10.12/24      Client LAN
Client 3    eth0        192.168.10.13/24      Client LAN
Server      eth0        192.168.20.10/24      Server LAN
----------------------------------------------------------------
VRRP VIP    eth0        192.168.10.250/24     Client LAN
VRRP VIP    eth1        10.0.0.5/29           Transit
----------------------------------------------------------------
```

## Docker Gateways:
```
-----------------------------------
Network            IPv4 Address
-----------------------------------
Client LAN         192.168.10.1
Transit            10.0.0.1
Server LAN         192.168.20.1
-----------------------------------
```

## Additional routing configuration:
```
----------------------------------------------------------------
Node        Destination Network     Next Hop       Interface
----------------------------------------------------------------
Clients     0.0.0.0/0               192.168.10.250 eth0
Router 2    192.168.10.0/24         10.0.0.5       eth0
----------------------------------------------------------------
```