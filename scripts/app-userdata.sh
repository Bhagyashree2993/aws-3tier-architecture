#!/bin/bash
# EC2 user data for the application tier (Ubuntu, private subnet).
# Installs Python, Flask and gunicorn and runs app.py on port 5000 as a service.
exec > /var/log/app-setup.log 2>&1
set -x

DB=feedback-db.cbos0aym69j6.ap-south-1.rds.amazonaws.com   # RDS endpoint
REPO=https://github.com/Bhagyashree2993/aws-3tier-architecture.git

export DEBIAN_FRONTEND=noninteractive
for i in 1 2 3 4 5; do apt-get update && apt-get install -y python3-pip python3-venv \
    python3-full default-mysql-client git && break; sleep 15; done

cd /home/ubuntu
sudo -u ubuntu git clone "$REPO" app-repo
sudo -u ubuntu cp app-repo/app.py app.py
sudo -u ubuntu cp app-repo/scripts/setup-db.sh setup-db.sh
sudo -u ubuntu cp app-repo/sql/schema.sql schema.sql
chmod +x setup-db.sh
sed -i "s/RDS-ENDPOINT/$DB/" app.py

sudo -u ubuntu python3 -m venv venv
sudo -u ubuntu venv/bin/pip install -r app-repo/requirements.txt

cat > /etc/systemd/system/flaskapp.service <<'UNIT'
[Unit]
Description=Feedback Flask app
After=network.target

[Service]
User=ubuntu
WorkingDirectory=/home/ubuntu
ExecStart=/home/ubuntu/venv/bin/gunicorn --bind 0.0.0.0:5000 --workers 2 app:app
Restart=always

[Install]
WantedBy=multi-user.target
UNIT

systemctl daemon-reload
systemctl enable --now flaskapp
