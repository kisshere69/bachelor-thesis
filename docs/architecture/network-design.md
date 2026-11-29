![alt text](image.png)



## Addressing table:
```
----------------------------------------------------------
Node        Interface   IPv4 Address        Connection
----------------------------------------------------------
Router 1	eth0	    192.168.10.254/24	LAN
Router 1	eth1	    10.0.0.2/29	WAN
Router 2	eth0	    192.168.20.254/24	LAN
Router 2	eth1	    10.0.0.3/29	WAN
Client 1	eth0	    192.168.10.11/24	Client LAN
Client 2	eth0	    192.168.10.12/24	Client LAN
Client 3	eth0	    192.168.10.13/24	Client LAN
Server	    eth0	    192.168.20.10/24	Server LAN
----------------------------------------------------------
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