# AWS 3-Tier Architecture: Feedback Application

A scalable, secure three-tier web application on AWS (region **ap-south-1, Mumbai**). Users submit feedback through a web form; Nginx serves the form and forwards API calls through an internal load balancer to a Flask backend, which stores each entry in Amazon RDS MySQL.
📄📄 **Project report:** [Download the PDF](https://raw.githubusercontent.com/Bhagyashree2993/aws-3tier-architecture/main/AWS_3Tier_Project_Report.pdf)

![Architecture diagram](docs/architecture.svg)

## Request flow

```text
Browser
   │  HTTP 80
   ▼
public-web-alb (internet-facing ALB, public subnets)
   │
   ▼
web-server-1 (Nginx: serves index.html, proxies /api/)
   │  /api/*
   ▼
app-internal-alb (internal ALB, private app subnets)
   │  port 5000
   ▼
app-server-1 (Flask + gunicorn)
   │  MySQL 3306
   ▼
feedback-db (Amazon RDS MySQL, isolated DB subnets) → feedbackdb.feedback
```

## AWS resources

| Tier | Resources | Subnets |
|------|-----------|---------|
| Network | VPC `3tier-vpc` 10.0.0.0/16, internet gateway `3tier-igw`, NAT gateway `3tier-nat`, 3 route tables | 6 × /24 across ap-south-1a and ap-south-1b |
| Web | `public-web-alb`, target group `web-tg` (HTTP 80), `web-server-1` (Nginx) | public-web-1a 10.0.1.0/24, public-web-1b 10.0.2.0/24 |
| Application | `app-internal-alb`, target group `app-tg` (HTTP 5000), `app-server-1` (Flask) | private-app-1a 10.0.3.0/24, private-app-1b 10.0.4.0/24 |
| Database | RDS MySQL `feedback-db` (db.t3.micro), subnet group `threetier-db-subnet-group` | private-db-1a 10.0.5.0/24, private-db-1b 10.0.6.0/24 |

### Security groups (each tier only trusts the tier in front of it)

| Security group | Inbound | Source |
|----------------|---------|--------|
| public-alb-sg | HTTP 80 | 0.0.0.0/0 |
| web-sg | HTTP 80 / SSH 22 | public-alb-sg / admin IP only |
| internal-alb-sg | HTTP 80 | web-sg |
| app-sg | TCP 5000 / SSH 22 | internal-alb-sg / web-sg |
| db-sg | MySQL 3306 | app-sg |

## Repository layout

| Path | What it is |
|------|------------|
| `index.html` | Feedback form (web tier) |
| `nginx.conf` | Nginx config with the `/api/` reverse proxy |
| `app.py` | Flask API: `GET /` health check, `POST /submit` saves feedback |
| `requirements.txt` | Python packages for the app tier |
| `sql/schema.sql` | Creates `feedbackdb` and the `feedback` table |
| `scripts/web-userdata.sh` | EC2 user data that sets up the web server |
| `scripts/app-userdata.sh` | EC2 user data that sets up the app server and the `flaskapp` service |
| `scripts/setup-db.sh` | Run once on the app server: creates the table and tests the API |
| `docs/` | Step-by-step guides for the app, database and proxy setup, plus the diagram |

## How to deploy

1. Create the VPC, subnets, internet gateway, NAT gateway and route tables listed above.
2. Create the five security groups.
3. Create the RDS MySQL instance `feedback-db` in the DB subnet group (not publicly accessible).
4. Create the internal ALB `app-internal-alb` with target group `app-tg` (HTTP 5000, health check `/`).
5. Launch the app server in `private-app-1a` with `scripts/app-userdata.sh` as user data (set `DB` to your RDS endpoint), and register it in `app-tg`.
6. Launch the web server in `public-web-1a` with `scripts/web-userdata.sh` as user data (set `ALB` to your internal ALB DNS name).
7. Create the internet-facing ALB `public-web-alb` with target group `web-tg` (HTTP 80) and register the web server.
8. SSH to the app server through the web server and run `./setup-db.sh`, typing the RDS password when asked.
9. Open `http://<public-web-alb DNS name>` and submit the form, then check the row with `SELECT * FROM feedbackdb.feedback;`.

> The database password is never stored in this repository. `app.py` keeps the placeholder `DB-PASSWORD`, which `setup-db.sh` replaces on the server.

## Clean up

Delete in this order to stop charges: load balancers → target groups → EC2 instances → RDS instance and DB subnet group → NAT gateway → Elastic IP → VPC.

## Credits

The application files (`app.py`, `index.html`, `nginx.conf`) and the guides in `docs/` are based on the course starter repository [Vennilavanguvi/Three-Tier-Architecture](https://github.com/Vennilavanguvi/Three-Tier-Architecture). The AWS deployment, scripts, SQL schema and documentation in this repository were added for this project.

**Author:** Bhagyashree ([@Bhagyashree2993](https://github.com/Bhagyashree2993))
