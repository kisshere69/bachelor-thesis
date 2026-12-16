# Development and Verification of a Local Network Infrastructure Based on Software Routers with the Application of QoS Mechanisms

## Project Overview

This repository demonstrates the practical development and implementation of a local IP network infrastructure using Linux-based software routers and Quality of Service mechanisms.

The project investigates two following areas:

- **QoS behaviour:** how traffic classification, bandwidth allocation and queue management affect network performance when different traffic types compete for limited resources.
- **Routing resilience:** how the network recovers when the primary software router fails, including the behaviour of active traffic flows during failover.

The environment runs locally on a single host using the Docker Desktop client. 

## Research Objectives

- Design and deploy a local network topology using Linux software routers.
- Configure IP addressing, routing and communication between separate network segments.
- Establish a baseline configuration and evaluate network behaviour without QoS policies.
- Configure QoS policies, including traffic classification, bandwidth allocation and queue management.
- Evaluate network performance under different traffic loads.
- Measure latency, jitter, packet loss and throughput.
- Implement redundant routing using VRRP and synchronized virtual IP addresses (VIPs).
- Verify failover behaviour during software-router process and container failures.
- Evaluate concurrent UDP and TCP traffic during failover.
- Identify limitations and failure scenarios, and formulate practical recommendations.


## Experimental Scope and Metrics


| Metric | Description |
|---|---|
| Latency | Round-trip time (RTT), measured using ICMP ping |
| Jitter | Variation in packet delay, measured for UDP traffic using iperf3 |
| Packet loss | Percentage of UDP packets not received by the destination |
| Throughput | Amount of data successfully transferred per unit of time |


## Technology Stack

| Technology | Purpose |
|---|---|
| Docker Desktop | Container runtime and local network environment |
| Docker Compose | Container and network orchestration |
| Linux | Software-router operating system |
| Keepalived / VRRP | Redundant gateway and virtual IP failover |
| Linux Traffic Control (`tc`) | QoS configuration and traffic shaping |
| HTB | Hierarchical bandwidth allocation |
| FQ-CoDel | Queue management |
| iperf3 | TCP throughput and UDP performance testing |
| `ping` | Connectivity and RTT measurements |
| `tcpdump` / Wireshark | Network traffic inspection |
| Git / GitHub | Version control and project documentation |


## Limitations

- The entire laboratory runs on a single physical host using Docker networks and containers.
- A Docker host failure would affect the entire laboratory and is outside the scope of the router failover tests.
- The failover tests represent the observed behaviour of this local topology, instead of a real production environment.

## Project Status

The local three-router topology, synchronized VRRP failover configuration and QoS mechanisms have been implemented and tested.