# Week 1 Activity: The CIDR Subnetting Game

**Teams:** 3–4 students

## How it works

Each team gets one brief card. Using only pen and paper (no calculators or online tools), plan the subnets and draw the network. The first team to present a correct, complete plan wins the round. Run 2 or 3 rounds.

### Brief A: Startup web app
VPC range `10.20.0.0/16`, region us-east-1 with 2 Availability Zones. You need a public subnet and a private subnet in each AZ, and each subnet must hold at least 200 instances.
**Answer:** four /24 subnets, for example `10.20.0.0/24` and `10.20.1.0/24` public, `10.20.10.0/24` and `10.20.11.0/24` private. A /24 gives 251 usable addresses in AWS.

### Brief B: Three-tier app
VPC range `172.16.0.0/20`, 2 AZs, three tiers (web, app, database), so 6 subnets of equal size.
**Answer:** 6 subnets need 3 extra bits (2³ = 8, which leaves 2 spare), so each subnet is a /23 with 512 addresses (507 usable). The subnets are `172.16.0.0/23`, `172.16.2.0/23`, `172.16.4.0/23`, `172.16.6.0/23`, `172.16.8.0/23` and `172.16.10.0/23`.

### Brief C: Peering trap
Team 1 has a dev VPC on `10.0.0.0/16`. Team 2 is asked to create a staging VPC that will later be peered with dev, and proposes `10.0.128.0/17`.
**Answer:** the ranges overlap, so peering will fail. Use a range that does not overlap, such as `10.1.0.0/16`.

### Bonus round
How many usable addresses does an AWS subnet of `10.0.5.0/28` have?
**Answer:** 16 − 5 = 11.

---

# Week 1 Quiz (10 questions)

Run it at the start of Session 2 or as a take-home.

1. At which OSI layer does a security group port rule mainly act?
   a) Layer 2 b) Layer 3 c) **Layer 4** d) Layer 7
2. Which of these addresses is private?
   a) 172.32.1.1 b) **192.168.4.20** c) 11.0.0.1 d) 8.8.8.8
3. How many addresses are in a /20 block?
   a) 1,024 b) 2,048 c) **4,096** d) 8,192
4. How many usable addresses does an AWS /24 subnet have?
   a) 256 b) 254 c) **251** d) 250
5. What makes an AWS subnet public?
   a) Its name contains "public" b) **Its route table sends 0.0.0.0/0 to an internet gateway** c) It has a NAT gateway inside it d) It has a network ACL
6. A private EC2 instance needs to download OS updates. What do you add?
   a) An internet gateway route in its own route table b) **A NAT gateway in a public subnet, with a route to it from the private subnet** c) An Elastic IP on the instance d) A second VPC
7. Which DNS record can point the root of a domain (example.com) at an ALB in Route 53?
   a) CNAME b) MX c) **Alias** d) TXT
8. `ping` to an EC2 instance fails, but `curl` to port 80 on it works. What is the most likely cause?
   a) The instance is down b) **ICMP is not allowed by the security group** c) DNS is broken d) The route table is wrong
9. Which load balancer can route `/api/*` and `/images/*` to different target groups?
   a) **Application Load Balancer** b) Network Load Balancer c) NAT gateway d) Internet gateway
10. Why might two VPCs on `10.0.0.0/16` and `10.0.0.0/20` fail to peer?
    a) They're in different regions b) **Their CIDR ranges overlap** c) /20 is too small to peer d) Peering needs a NAT gateway

**Answers:** 1c, 2b, 3c, 4c, 5b, 6b, 7c, 8b, 9a, 10b
