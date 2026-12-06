# Month 3, Week 1, Session 1: Networking for Cloud Engineers

**Module:** 3, Advanced Networking & Infrastructure
**Slides:** [M3 W1 – Networking for Cloud Engineers](https://claude.ai/artifact/HragTGkPUD79W7YXABVzps) · [Google Slides version](https://docs.google.com/presentation/d/1EnbdZwZuonWY3cYPr5fSuss7vnfLSlnpsQ6LUK9DTkM/edit) · [PDF copy](slides/m3-w1-networking-for-cloud-engineers.pdf)

## Learning objectives

By the end of this session you should be able to:

1. Explain the OSI and TCP/IP models and place common protocols and AWS services in the right layer.
2. Describe what happens, step by step, when a browser loads a website.
3. Tell public IP addresses from private ones and read CIDR notation.
4. Split an address range into subnets and work out how many usable hosts each one has.
5. Explain what NAT and load balancers do, and when you would use each.

---

## 1. Why networking matters in the cloud

Every cloud outage post-mortem eventually mentions a security group, a route table, DNS or an expired certificate. In the cloud you build the network yourself: you choose the address ranges, draw the subnets, decide what can reach the internet and write the firewall rules. If you can't reason about packets, you can't debug your own infrastructure.

## 2. The layer models

| OSI layer | TCP/IP layer | What it does | Examples | Where you meet it in AWS |
|---|---|---|---|---|
| 7 Application | Application | Data the app understands | HTTP, DNS, SSH | ALB, Route 53, API Gateway |
| 6 Presentation | Application | Encoding, encryption | TLS | ACM certificates |
| 5 Session | Application | Keeping conversations open | TLS sessions | |
| 4 Transport | Transport | Ports, reliable or fast delivery | TCP, UDP | NLB, security group port rules |
| 3 Network | Internet | Addressing and routing between networks | IP, ICMP | VPC, subnets, route tables, NACLs |
| 2 Data link | Link | Delivery on the local network | Ethernet, ARP | Managed by AWS |
| 1 Physical | Link | Cables and signals | Fibre, Wi-Fi | Managed by AWS |

A practical way to use the model when debugging is to work from the bottom up. Can I reach the IP (L3, `ping`)? Is the port open (L4, `nc -zv host 443`)? Does the app answer correctly (L7, `curl -v`)?

## 3. Protocols you will use every day

- **HTTP/HTTPS (TCP 80/443):** request and response. Learn to read status codes: 2xx success, 3xx redirect, 4xx client error, 5xx server error.
- **SSH (TCP 22):** encrypted remote shell using key pairs. The private key stays on your laptop; the public key sits in `~/.ssh/authorized_keys` on the server.
- **ICMP:** used by `ping` and `traceroute`. It has no ports. Many cloud setups block it by default, so a failed ping does not always mean a host is down.
- **DNS (UDP/TCP 53):** turns names into IP addresses.

### What happens when you open https://example.com

1. The browser checks its cache, then asks the operating system's resolver.
2. The resolver asks a recursive DNS server, which walks the chain: root servers, then `.com` servers, then the domain's authoritative servers. The answer comes back as an A (IPv4) or AAAA (IPv6) record.
3. The browser opens a TCP connection to that IP on port 443 (SYN, SYN-ACK, ACK).
4. A TLS handshake checks the certificate and agrees encryption keys.
5. The browser sends `GET /`, the server returns a response, and the page renders.

Each step can fail on its own, which is why you troubleshoot one step at a time.

### Common DNS record types

| Record | Purpose |
|---|---|
| A / AAAA | Name to IPv4 / IPv6 address |
| CNAME | Name to another name |
| MX | Mail servers for a domain |
| TXT | Free text, often used for domain verification |
| NS | Which servers are authoritative for the zone |
| Alias (Route 53 only) | Like a CNAME, but allowed at the domain root and pointing at AWS resources such as an ALB |

## 4. IP addressing and CIDR

An IPv4 address is 32 bits, written as four numbers from 0 to 255: `10.0.1.25`.

### Private ranges (RFC 1918)

These are not routed on the public internet. You use them inside VPCs and home networks.

| Range | CIDR | Size |
|---|---|---|
| 10.0.0.0 – 10.255.255.255 | 10.0.0.0/8 | about 16.7 million addresses |
| 172.16.0.0 – 172.31.255.255 | 172.16.0.0/12 | about 1 million addresses |
| 192.168.0.0 – 192.168.255.255 | 192.168.0.0/16 | 65,536 addresses |

Anything outside these (and a few other reserved blocks) is a public address.

### Reading CIDR

`10.0.0.0/16` means the first 16 bits are fixed as the network part and the remaining 16 bits are free for hosts.

- Addresses in a block = 2^(32 − prefix)
- /16 → 65,536, /20 → 4,096, /24 → 256, /28 → 16

**AWS reserves 5 addresses in every subnet:** the network address, the VPC router (+1), DNS (+2), one reserved for future use (+3) and the last address. So a /24 subnet in AWS gives you 251 usable addresses, not 254. AWS VPCs can be between /16 and /28.

### Worked example

You get `10.0.0.0/16` and need 4 subnets of equal size.

- 4 subnets need 2 extra bits (2² = 4), so each subnet is a /18.
- Each /18 holds 2^14 = 16,384 addresses.
- Subnets: `10.0.0.0/18`, `10.0.64.0/18`, `10.0.128.0/18`, `10.0.192.0/18`.

In practice teams rarely carve a VPC into a few huge blocks. A common layout gives each subnet a /24 or /20 and leaves gaps for growth:

| Subnet | AZ | CIDR |
|---|---|---|
| public-a | us-east-1a | 10.0.0.0/24 |
| public-b | us-east-1b | 10.0.1.0/24 |
| private-a | us-east-1a | 10.0.10.0/24 |
| private-b | us-east-1b | 10.0.11.0/24 |

**Plan for peering from day one:** two VPCs with overlapping ranges cannot be peered. Give every environment its own range (for example dev `10.0.0.0/16`, staging `10.1.0.0/16`, prod `10.2.0.0/16`).

## 5. Routing

A route table is a list of "to reach this destination, send traffic here" rules. The most specific match wins.

| Destination | Target | Meaning |
|---|---|---|
| 10.0.0.0/16 | local | Traffic inside the VPC stays inside it |
| 0.0.0.0/0 | igw-xxxx | Everything else goes to the internet gateway |

In AWS a subnet is **public** only because its route table sends `0.0.0.0/0` to an internet gateway. The name you give the subnet has no effect.

## 6. NAT

Private instances need to download updates without being reachable from the internet. Network Address Translation solves this: outbound traffic leaves through a NAT device that swaps the private source IP for its own public one, and replies come back the same way. Connections cannot start from the outside.

In AWS:
- **Internet gateway:** two-way internet access for resources with public IPs.
- **NAT gateway:** outbound-only access for private subnets. It lives in a public subnet and is billed per hour and per GB processed, so delete it when a lab is over.

## 7. Load balancers

A load balancer spreads traffic across several servers, checks their health and stops sending traffic to failed ones.

| | Application Load Balancer (L7) | Network Load Balancer (L4) |
|---|---|---|
| Understands | HTTP/HTTPS: paths, headers, hostnames | TCP/UDP connections |
| Typical use | Web apps, APIs, routing `/api` and `/web` to different services | Very high throughput, static IPs, non-HTTP protocols |
| TLS | Ends TLS at the load balancer | Can pass TLS through or end it |

## 8. Key takeaways

- Debug from the bottom of the stack upwards: IP, then port, then application.
- CIDR maths decides how many hosts fit in a subnet; in AWS subtract 5 per subnet.
- A route to an internet gateway is what makes a subnet public.
- A NAT gateway gives private instances outbound access only.
- Choose an ALB for HTTP traffic and an NLB for raw TCP/UDP or static IPs.

## Further reading

- AWS VPC User Guide: docs.aws.amazon.com/vpc/latest/userguide
- Google Cloud VPC overview: cloud.google.com/vpc/docs/overview
- A CIDR calculator such as cidr.xyz, for checking your subnet maths
