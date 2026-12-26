# Flask Application Setup on Ubuntu EC2 (App Tier)

Run these on **app-server-1** (private subnet). `scripts/app-userdata.sh` does all of this automatically at launch.

## 1. Update the system and install packages

```bash
sudo apt update
sudo apt install -y python3-pip python3-venv python3-full default-mysql-client git
mysql --version
```

## 2. Get the code

```bash
git clone https://github.com/Bhagyashree2993/aws-3tier-architecture.git app-repo
cp app-repo/app.py ~/app.py
```

## 3. Create a virtual environment and install dependencies

```bash
python3 -m venv venv
source venv/bin/activate
pip install -r app-repo/requirements.txt
```

`cryptography` is included because PyMySQL needs it to log in to RDS MySQL 8.

## 4. Run Flask as a service on port 5000

```bash
sudo systemctl enable --now flaskapp    # unit file is created by scripts/app-userdata.sh
sudo systemctl status flaskapp --no-pager | head -5
```

## 5. Verify

```bash
curl localhost:5000
```

Expected output:

```json
{"status": "Flask is running"}
```
