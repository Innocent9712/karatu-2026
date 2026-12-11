# Month 3, Week 1, Session 2 Lab: Linux Networking and Your First VPC

**Cloud:** AWS, region us-east-1 (N. Virginia)
**You need:** your own AWS account, set up using `00-aws-account-setup.md` (MFA, admin user, budget alert), and a browser.
**Estimated cost:** a few cents: a t3.micro and its public IPv4 address are both billed by the hour (if your account has free-tier credits, they cover it). Finish the cleanup section so nothing keeps running.

## How this lab works

Your instructor runs through this whole lab live in the session while you watch and join in through the chat. Afterwards, repeat it in your own AWS account using this guide, then send in the take-home at the end.

- **Part 1:** use the Linux network toolkit on an EC2 instance, then find and fix two planted network faults.
- **Part 2:** plan and build a VPC with public and private subnets across two Availability Zones.
- **Cleanup and take-home.**

Tip: keep notes during the live session. The commands and the reasoning behind each fix are what you'll need when you do it yourself.

---

## Part 1: The Linux network toolkit

### 1.1 Launch an instance

1. In the EC2 console, click **Launch instance**.
2. Name: `net-lab-<yourname>`. AMI: **Amazon Linux 2023**. Type: **t3.micro**.
3. Key pair: **Proceed without a key pair** (you will connect with EC2 Instance Connect).
4. Network: default VPC, **Auto-assign public IP: Enable**.
5. Security group: under **Network settings → Edit**, create one called `net-lab-sg` with two inbound rules:
   - **SSH (22)**, source **Custom**, then pick the prefix list **com.amazonaws.us-east-1.ec2-instance-connect**. Browser-based Instance Connect reaches your instance from AWS's Instance Connect addresses, not from your own IP, so "My IP" would lock you out.
   - **HTTP (80)** from **My IP**.
6. Launch, wait for **Running**, then select the instance and click **Connect → EC2 Instance Connect → Connect**.

### 1.2 Look around

Run each command and note what it tells you.

```bash
# Interfaces and addresses: find your private IP and the interface name
ip addr show

# Routing table: which gateway does traffic leave through?
ip route

# Listening ports: what is the machine serving?
sudo ss -tulpn

# DNS: who resolves names for this host?
resolvectl status | head -20
```

Install the extra tools:

```bash
sudo dnf install -y bind-utils traceroute tcpdump nmap-ncat
```

### 1.3 Follow a request through the stack

```bash
# Layer 7 down: DNS lookup
dig example.com
dig +short example.com
dig +trace example.com | tail -20      # watch the root → .com → authoritative chain

# Layer 3: the path packets take
traceroute -n example.com

# Layer 4: is the port open?
nc -zv example.com 443

# Layer 7: full HTTP conversation, including the TLS handshake
curl -v https://example.com -o /dev/null
```

**Questions to answer in your lab notes:**
1. What is your instance's private IP, and which subnet range is it in?
2. What is the IP of your default gateway? (Hint: it is the subnet's network address + 1.)
3. Which DNS server answers your queries, and what is its address? (Hint: the VPC base address + 2.)
4. What HTTP status code does example.com return?

### 1.4 Watch packets

Open a second Instance Connect tab. In tab 1:

```bash
sudo tcpdump -n -i any port 53
```

In tab 2, run `dig openai.com`. Watch the query and the answer appear in tab 1, then stop tcpdump with `Ctrl+C`.

### 1.5 Break-and-fix challenge

`break-network.sh` is in this week's `files/` folder in the course repo. In the session you saw the faults diagnosed live; now find them yourself, and try not to read the script first. To get it onto your instance, run `cat > break-network.sh`, paste the script, press `Ctrl+D`, then run it:

```bash
sudo bash break-network.sh
```

It plants two faults. For each one, write down the symptom, the command that revealed it, the root cause and your fix.

| # | Symptom to start from |
|---|---|
| 1 | `curl http://example.com` fails, even though `dig example.com` still works |
| 2 | The website on this instance cannot be reached at `http://<public-ip>` from your browser |

Tips:
- Read the exact error. Add `-v` to `curl` to see which address it tried and why it failed; the one-line error hides the detail.
- "Refused" and "timed out" mean different things. Look them up in `files/net-tools-cheatsheet.md`.
- The tools you need are all in sections 1.2 to 1.4.

---

## Part 2: Plan and build a VPC

### 2.1 Plan it on paper first

Fill in this table before you open the console.

| Subnet | AZ | CIDR | Public or private |
|---|---|---|---|
| public-a | us-east-1a | | public |
| public-b | us-east-1b | | public |
| private-a | us-east-1a | | private |
| private-b | us-east-1b | | private |

VPC range: `10.<your student number>.0.0/16`, using the number your instructor gave you (1 to 250). Every subnet must hold at least 200 hosts. In the session you saw one plan worked out; yours uses your own range.

### 2.2 Build it in the console

1. **VPC → Your VPCs → Create VPC → VPC only.** Name `lab-vpc`, IPv4 CIDR from your plan.
2. **Subnets → Create subnet.** Create the four subnets from your table, choosing the right AZ for each.
3. **Internet gateways → Create.** Name `lab-igw`, then **Actions → Attach to VPC** and pick `lab-vpc`.
4. **Route tables → Create.** Name `public-rt`, VPC `lab-vpc`. Add the route `0.0.0.0/0 → lab-igw`. Under **Subnet associations**, associate `public-a` and `public-b`.
5. Leave the private subnets on the VPC's main route table, which only has the `local` route.
6. On `public-a` and `public-b`, choose **Actions → Edit subnet settings → Enable auto-assign public IPv4 address**.

### 2.3 Prove it works

1. Launch a t3.micro in `public-a` (same settings as Part 1, but in `lab-vpc` with a new security group allowing SSH from the **com.amazonaws.us-east-1.ec2-instance-connect** prefix list). Connect with Instance Connect and run `curl -I https://example.com`. It should succeed.
2. Launch a t3.micro in `private-a` with no public IP. Try to connect: Instance Connect will fail. Explain why in your notes.
3. **Stretch:** use **VPC → Reachability Analyzer** to test a path from the internet gateway to each instance on port 22 and compare the results. (Reachability Analyzer charges a small fee per analysis.)

**Do not create a NAT gateway today.** It is billed by the hour and is covered in Week 2.

---

## Cleanup (required)

1. Terminate all three instances.
2. Delete `lab-vpc` (this also deletes its subnets, route tables and the attached internet gateway once the instances are gone).
3. Delete the `net-lab-sg` security group from the default VPC.

## Take-home submission

When you have finished and cleaned up, send your instructor:
- Answers to the four questions in 1.3.
- Your break-and-fix log for the two faults.
- Your completed subnet plan and a screenshot of the VPC resource map (**VPC → Your VPCs → lab-vpc → Resource map**), taken before cleanup.
- Your explanation of why Instance Connect fails for the private instance.
- A screenshot of **EC2 → Instances** showing all three instances terminated.
