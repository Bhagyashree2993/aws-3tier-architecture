# Configure Amazon RDS for the Flask Application (DB Tier)

Run these on **app-server-1**. The RDS security group `db-sg` only allows MySQL 3306 from `app-sg`, so this cannot be done from the web server or your laptop.

## Quick way

```bash
./setup-db.sh     # asks for the RDS password, creates the table, restarts Flask and tests it
```

## Manual steps

### 1. Connect to RDS

```bash
mysql -h <RDS-ENDPOINT> -u admin -p
```

### 2. Create the database and table

```sql
CREATE DATABASE feedbackdb;
USE feedbackdb;

CREATE TABLE feedback (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100),
    email VARCHAR(100),
    feedback TEXT,
    created TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

SHOW TABLES;
DESCRIBE feedback;
```

### 3. Point Flask at RDS

Edit `~/app.py` and replace the placeholders `RDS-ENDPOINT` and `DB-PASSWORD` with your endpoint and password, then:

```bash
sudo systemctl restart flaskapp
```

### 4. Test the API

```bash
curl -X POST http://localhost:5000/submit \
  -H "Content-Type: application/json" \
  -d '{"name":"Test","email":"t@t.com","feedback":"Hello RDS!"}'
```

Expected response:

```json
{"message": "Feedback submitted successfully!"}
```

### 5. Verify the data

```bash
mysql -h <RDS-ENDPOINT> -u admin -p -e "SELECT * FROM feedbackdb.feedback;"
```
