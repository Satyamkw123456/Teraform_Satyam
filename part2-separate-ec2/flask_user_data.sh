#!/bin/bash
set -e

apt-get update -y
apt-get install -y python3 python3-pip python3-venv

mkdir -p /opt/flask-backend
cd /opt/flask-backend

echo '${requirements_b64}' | base64 -d > requirements.txt
echo '${app_py_b64}' | base64 -d | gunzip > app.py

python3 -m venv venv
./venv/bin/pip install -r requirements.txt
nohup ./venv/bin/python app.py > /var/log/flask.log 2>&1 &
