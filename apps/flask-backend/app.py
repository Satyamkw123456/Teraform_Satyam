from datetime import datetime, timezone
import socket
from flask import Flask, request, jsonify
from flask_cors import CORS

app = Flask(__name__)
CORS(app)

submissions_store = []

@app.route("/", methods=["GET"])
@app.route("/health", methods=["GET"])
@app.route("/api/health", methods=["GET"])
def health():
    return jsonify({
        "status": "healthy",
        "service": "flask-backend",
        "message": "Flask Backend is running!",
        "host": socket.gethostname(),
        "total_submissions": len(submissions_store)
    }), 200

@app.route("/submissions", methods=["GET"])
@app.route("/api/submissions", methods=["GET"])
def get_submissions():
    return jsonify({
        "host": socket.gethostname(),
        "count": len(submissions_store),
        "submissions": submissions_store
    }), 200

@app.route("/submit", methods=["POST"])
@app.route("/api/submit", methods=["POST"])
def submit():
    data = request.get_json(silent=True) if request.is_json else request.form.to_dict()
    data = data or {}
    name = (data.get("name") or "").strip()
    email = (data.get("email") or "").strip()
    role = (data.get("role") or "DevOps / Cloud").strip()
    message = (data.get("message") or "").strip()
    if not name or not email:
        return jsonify({"error": "Both 'name' and 'email' are required."}), 400
    entry = {
        "id": len(submissions_store) + 1,
        "name": name,
        "email": email,
        "role": role,
        "message": message or None,
        "timestamp": datetime.now(timezone.utc).isoformat()
    }
    submissions_store.insert(0, entry)
    submissions_store[:] = submissions_store[:20]
    return jsonify({
        "status": "success",
        "message": f"Data received successfully for {name}!",
        "backend_host": socket.gethostname(),
        "total_submissions": len(submissions_store),
        "received_data": entry
    }), 200

if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5000, debug=False)
