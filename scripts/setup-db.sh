#!/bin/bash
# Run once on the app server after RDS is available:  ./setup-db.sh
# Asks for the RDS master password, so it is never stored in Git.
set -e
DB=$(grep -oP "'host':\s*'\K[^']+" ~/app.py)

read -s -p "Type your RDS master password: " PW; echo
PW="$PW" python3 -c "import os,pathlib; f=pathlib.Path.home()/'app.py'; f.write_text(f.read_text().replace('DB-PASSWORD', os.environ['PW']))"

mysql -h "$DB" -u admin -p"$PW" < ~/schema.sql
sudo systemctl restart flaskapp
sleep 3

curl -s -X POST http://localhost:5000/submit -H "Content-Type: application/json" \
  -d '{"name":"Test","email":"t@t.com","feedback":"Hello RDS!"}'
echo
mysql -h "$DB" -u admin -p"$PW" -e "SELECT * FROM feedbackdb.feedback;"
