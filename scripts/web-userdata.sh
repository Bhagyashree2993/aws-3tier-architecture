#!/bin/bash
# EC2 user data for the web tier (Ubuntu, public subnet).
# Installs Nginx, serves index.html and proxies /api/ to the internal ALB.
exec > /var/log/web-setup.log 2>&1
set -x

ALB=internal-app-internal-alb-665679017.ap-south-1.elb.amazonaws.com   # internal ALB DNS name
REPO=https://github.com/Bhagyashree2993/aws-3tier-architecture.git

export DEBIAN_FRONTEND=noninteractive
for i in 1 2 3 4 5; do apt-get update && apt-get install -y nginx git && break; sleep 15; done

cd /home/ubuntu
sudo -u ubuntu git clone "$REPO" app-repo
mkdir -p /usr/share/nginx/html
cp app-repo/index.html /usr/share/nginx/html/index.html
cp app-repo/index.html /var/www/html/index.html

cp /etc/nginx/nginx.conf /etc/nginx/nginx.conf.bak
cp app-repo/nginx.conf /etc/nginx/nginx.conf
sed -i "s#internal-private-Loadbalancer-DNS#$ALB#" /etc/nginx/nginx.conf

# Wait until the internal ALB name resolves, then start Nginx
for i in $(seq 1 60); do getent hosts "$ALB" && break; sleep 10; done
nginx -t && systemctl enable nginx && systemctl restart nginx
