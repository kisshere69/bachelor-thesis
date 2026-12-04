# Development and Verification of a Local Network Infrastructure Based on Software Routers with the Application of QoS Mechanisms

## Project Overview

This repository demonstrates the practical development and implementation of a local
IP network infrastructure using Linux-based software routers and Quality
of Service mechanisms.

The project aims to investigate how QoS policies affect network
performance when different types of traffic compete for limited network
resources.

## Research Objectives

The main objectives of the practical work are:

-   Design and deploy a local network topology using Linux software
    routers.
-   Configure IP addressing, routing and communication between network
    segments.
-   Establish a baseline network configuration and test without QoS
    policies.
-   Configure and apply QoS policies, including traffic classification, queuing disciplines and prioritisation.
-   Evaluate network performance under different traffic loads.
-   Perform functional and load tests and measure key network performance parameters (latency, jitter, packet loss, throughput).
-   Identify use-case scenarios in which the network ceases to meet the required quality of service.
-   Formulate practical recommendations for QoS configuration

## Experimental Scope

The research will focus on four primary network performance metrics:
```
  -------------------------------------------------------------------------------------------------
  Metric                              Description
  ----------------------------------- -------------------------------------------------------------
  Latency                             Round-trip time (RTT)
  Jitter                              Variation in packet delay
  Packet Loss                         Percentage of packets not received
  Throughput                          Amount of data successfully transferred per unit of time
  -------------------------------------------------------------------------------------------------
```

The experiment will compare two configurations:

1.  **Baseline:** Network operation without QoS mechanisms.
2.  **QoS-enabled:** Network operation with selected QoS mechanisms.

Both configurations will be evaluated under comparable traffic
conditions and network loads.

## Technology Stack
```
  --------------------------------------------------------------------------
  Technology                     Purpose
  --------------------------------------------------------------------------
  Docker Desktop                 Container runtime and network environment
  Docker Compose                 Container and network orchestration
  Linux                          Software router operating system
  Linux Traffic Control (`tc`)   QoS configuration
  TBF                            Bandwidth limiting for Baseline testing
  HTB                            Hierarchical bandwidth allocation
  FQ-CoDel                       Queue management
  iperf3                         Throughput and UDP performance testing
  ping                           RTT measurements
  tcpdump / Wireshark            Network traffic inspection
  Git / GitHub                   Version control and project documentation
```

## Expected Outcome

The expected outcome is a reproducible local network prototype that
demonstrates the operation of Linux software routers and allows
quantitative comparison of network performance with and without QoS
mechanisms.

The results will be used to evaluate the research hypothesis, identify
performance trade-offs and document the limitations of a single-host
virtual network environment.

## Project Status
Active phase of architecture testing and QoS mechanisms implementation.