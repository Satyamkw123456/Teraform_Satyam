#!/bin/bash
set -e

apt-get update -y
apt-get install -y python3 python3-pip python3-venv curl

# Install Node.js 20 LTS
curl -fsSL https://deb.nodesource.com/setup_20.x | bash -
apt-get install -y nodejs

# --- Flask Backend (Port 5000) ---
mkdir -p /opt/flask-backend
cd /opt/flask-backend

cat <<EOF > app.py
from flask import Flask, jsonify
from flask_cors import CORS
import socket

app = Flask(__name__)
CORS(app)

@app.route("/api/health")
def health():
    return jsonify({"status": "healthy", "service": "flask-backend"})

@app.route("/api/message")
def message():
    return jsonify({
        "message": "Hello from Flask Backend!",
        "host": socket.gethostname()
    })

if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5000)
EOF

python3 -m venv venv
./venv/bin/pip install flask flask-cors
nohup ./venv/bin/python app.py > /var/log/flask.log 2>&1 &

# --- Express Frontend (Port 3000) ---
mkdir -p /opt/express-frontend
cd /opt/express-frontend

cat <<EOF > package.json
{
  "name": "express-frontend",
  "version": "1.0.0",
  "main": "index.js",
  "scripts": { "start": "node index.js" },
  "dependencies": { "express": "^4.21.0" }
}
EOF

cat <<EOF > index.js
const express = require("express");
const app = express();
const PORT = 3000;
const BACKEND_URL = "http://localhost:5000";

app.get("/health", (req, res) => {
  res.json({ status: "healthy", service: "express-frontend" });
});

app.get("/", async (req, res) => {
  let backendMsg = "Could not reach Flask backend";
  try {
    const response = await fetch(\`\${BACKEND_URL}/api/message\`);
    const data = await response.json();
    backendMsg = \`\${data.message} (Host: \${data.host})\`;
  } catch (err) {
    backendMsg = \`Error: \${err.message}\`;
  }
  res.send(\`<h1>Part 1: Single EC2 - Express Frontend</h1><p><strong>Flask Backend:</strong> \${backendMsg}</p>\`);
});

app.listen(PORT, "0.0.0.0", () => console.log("Express running on port " + PORT));
EOF

npm install --production
nohup npm start > /var/log/express.log 2>&1 &