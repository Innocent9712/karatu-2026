#!/usr/bin/env bash
# Month 3, Week 1 lab: plants three network faults on an Amazon Linux 2023 instance.
# Run with: sudo bash break-network.sh
set -euo pipefail

if [[ $EUID -ne 0 ]]; then
  echo "Run this with sudo." >&2
  exit 1
fi

echo "Setting up the lab web server..."
dnf install -y -q nginx >/dev/null
echo "<h1>Week 1 lab: you fixed it</h1>" > /usr/share/nginx/html/index.html

# Fault 1: a bad hosts-file entry hijacks example.com
grep -q "example.com" /etc/hosts || echo "127.0.0.2   example.com www.example.com" >> /etc/hosts

# Fault 2: a blackhole route silently drops traffic to 1.1.1.1
ip route replace blackhole 1.1.1.1/32

# Fault 3: nginx listens on 8080 while the security group only allows 80
sed -i -E 's/listen\s+80;/listen       8080;/; s/listen\s+\[::\]:80;/listen       [::]:8080;/' /etc/nginx/nginx.conf
systemctl enable --now nginx >/dev/null 2>&1
systemctl restart nginx

echo "Done. Three faults are in place. Good luck."
