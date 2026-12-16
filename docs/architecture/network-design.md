## Architectural Considerations

- The laboratory includes three client instances, a server, and three software routers. 
- **Router1** operates as the primary gateway for **Clients 1-3**.
- **Router3** provides a redundant backup path.
- **Router2** connects the transit network to the **server** LAN.

![alt text](network-design-v2.png)


## Network Architecture

| Network segment | IPv4 network | Purpose |
|---|---|---|
| Client LAN | `192.168.10.0/24` | Connects the clients and client-facing interfaces of Router1 and Router3 |
| Transit | `10.0.0.0/29` | Interconnects Router1, Router2 and Router3 |
| Server LAN | `192.168.20.0/24` | Connects the server and Router2 |

## Addressing Table

| Node | Interface | IPv4 address | Connection |
|---|---|---|---|
| Router1 | `eth0` | `192.168.10.254/24` | Client LAN |
| Router1 | `eth1` | `10.0.0.2/29` | Transit |
| Router2 | `eth0` | `10.0.0.3/29` | Transit |
| Router2 | `eth1` | `192.168.20.254/24` | Server LAN |
| Router3 | `eth0` | `192.168.10.253/24` | Client LAN |
| Router3 | `eth1` | `10.0.0.4/29` | Transit |
| Client1 | `eth0` | `192.168.10.11/24` | Client LAN |
| Client2 | `eth0` | `192.168.10.12/24` | Client LAN |
| Client3 | `eth0` | `192.168.10.13/24` | Client LAN |
| Server | `eth0` | `192.168.20.10/24` | Server LAN |

## Docker Gateways

| Docker network | Gateway address |
|---|---|
| Client LAN | `192.168.10.1` |
| Transit | `10.0.0.1` |
| Server LAN | `192.168.20.1` |

## VRRP Virtual IP Addresses

Router1 and Router3 use two synchronized VRRP instances in a Keepalived sync group:

| Virtual IP | Interface | VRRP instance | VRID | Purpose |
|---|---|---|---:|---|
| `192.168.10.250/24` | Client LAN (`eth0`) | `VI_51` | 51 | Default gateway for clients |
| `10.0.0.5/29` | Transit (`eth1`) | `VI_52` | 52 | Stable next hop for Router2 |


Based on Priority and Router's instance availability the VRRP role `MASTER` is assigned.

| Router | Normal VRRP role | Priority |
|---|---|---:|
| Router1 | MASTER | 150 |
| Router3 | BACKUP | 100 |


## Routing

- Client1, Client2 and Client3 use `192.168.10.250` as their default gateway.
- Router2 has a static route for `192.168.10.0/24` via `10.0.0.5`.
- The transit VIP `10.0.0.5` moves between Router1 and Router3 together with the client-facing VIP.

This design avoids changing Router2's route during failover. Router2 always uses the same next-hop address, while VRRP moves ownership of that address to the active router.