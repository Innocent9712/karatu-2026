# Linux Network Tools Cheat Sheet

| Question | Command | Layer |
|---|---|---|
| What are my IP addresses? | `ip addr show` (or `ip -br a`) | 3 |
| Where does my traffic go? | `ip route` | 3 |
| Can I reach this host? | `ping -c 4 <host>` (ICMP may be blocked) | 3 |
| What path do packets take? | `traceroute -n <host>` | 3 |
| What is listening on this machine? | `sudo ss -tulpn` | 4 |
| Is a remote port open? | `nc -zv <host> <port>` | 4 |
| What does DNS say? | `dig <name>`, `dig +short <name>`, `dig +trace <name>` | 7 |
| What will my apps resolve? | `getent ahosts <name>` (includes `/etc/hosts`) | 7 |
| Which DNS server am I using? | `resolvectl status` | 7 |
| Does the web app answer? | `curl -v http://<host>` / `curl -I https://<host>` (`-v` shows which address curl tried and why it failed) | 7 |
| What is on the wire? | `sudo tcpdump -n -i any port 53` | all |

## Reading the result

| You see | It usually means |
|---|---|
| Timeout, nothing happens | A firewall, security group or NACL drops the packets, or a route is missing |
| Connection refused (curl: "Could not connect to server"; browser: "refused to connect") | The packet arrived but no process is listening on that port |
| `Could not resolve host` | DNS failure: check `resolvectl status` and `getent ahosts <name>` |
| `No route to host` | Routing problem or an explicit reject |
| HTTP 5xx | The network is fine; the application or its backend failed |

## AWS-specific reminders

- AWS reserves 5 addresses in every subnet: the first four and the last.
- The VPC DNS server is at the VPC base address + 2 (for example 10.0.0.2). It is also reachable at 169.254.169.253.
- Security groups are stateful (return traffic is allowed automatically). Network ACLs are stateless (you must allow both directions).
