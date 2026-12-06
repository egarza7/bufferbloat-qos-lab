# Bufferbloat and QoS Lab

A three-VM lab in UTM (Apple M1 Mac) that reproduces bufferbloat and fixes it with fq_codel. Final project for a computer networks course.

## What it shows

A Linux router limits traffic to 10 Mbit/s. With a large FIFO buffer (bfifo, 500,000 bytes), ping latency during an iperf3 transfer averaged about 507 ms. With fq_codel on the same link it averaged about 43 ms, with nearly the same throughput.

## Topology

| VM | Test address | Role |
| --- | --- | --- |
| client | 192.168.10.2/24 | ping, iperf3 client |
| router | 192.168.10.1/24 and 192.168.20.1/24 | forwarding, tc queue, tcpdump |
| server | 192.168.20.2/24 | iperf3 server |

All three VMs share one UTM Host Only network. The router is the gateway for both subnets (router-on-a-stick).

## Repository contents

- `configs/` - `lab-queue.sh` (builds the 10 Mbit/s bottleneck and switches queues), netplan files for each VM, and the router's sysctl file
- `captures/` - `bloat.pcap` and `fixed.pcap`, router captures of the second run
- `ping-idle.txt` - ping with no load
- `ping-bloat.txt`, `iperf-bloat.txt`, `ping-fixed.txt`, `iperf-fixed.txt` - first run
- `ping-bloat2.txt`, `iperf-bloat2.txt`, `ping-fixed2.txt`, `iperf-fixed2.txt` - second run (used in the report)

## How to reproduce

1. Create three Ubuntu Server VMs in UTM with the addresses above and apply the netplan files in `configs/`.
2. On the router, enable forwarding: `sudo sysctl -w net.ipv4.ip_forward=1`.
3. On the server: `iperf3 -s -D`.
4. On the router, set the queue: `sudo ./lab-queue.sh bloat` (or `fix`, or `off`).
5. On the client, run the load and the ping together:
   `iperf3 -c 192.168.20.2 -t 25 > iperf.txt &` then `ping -c 20 192.168.20.2 | tee ping.txt`
6. Optional capture on the router:
   `sudo tcpdump -i enp0s1 -n -s 128 -w out.pcap '(icmp or tcp port 5201) and host 192.168.20.2'`

In Wireshark, the filter `icmp.type == 8 && icmp.seq == 15` shows each forwarded echo request twice. The time between the two copies is the time it spent in the router's queue.

## Tools

UTM (QEMU), Ubuntu Server 26.04.1 LTS ARM64, iproute2 `tc` (htb, bfifo, fq_codel), iperf3, ping, tcpdump, Wireshark.
