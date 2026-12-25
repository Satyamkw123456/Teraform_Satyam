#!/bin/bash
set -e

apt-get update -y
apt-get install -y curl

curl -fsSL https://deb.nodesource.com/setup_22.x | bash -
apt-get install -y nodejs

mkdir -p /opt/express-frontend/public
cd /opt/express-frontend

echo '${package_json_b64}' | base64 -d > package.json
echo '${index_js_b64}' | base64 -d | gunzip > index.js
echo '${index_html_b64}' | base64 -d | gunzip > public/index.html

npm install --omit=dev
BACKEND_URL="http://${flask_private_ip}:5000" PORT=3000 nohup node index.js > /var/log/express.log 2>&1 &
