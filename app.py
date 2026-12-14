"""
sre-observability-app
A lightweight Flask microservice instrumented with Prometheus metrics
and a dedicated /health endpoint for SRE/DevOps pipelines.
"""
import time
from datetime import datetime, timezone
from flask import Flask, jsonify, request, Response
from prometheus_client import Counter, Histogram, generate_latest, CONTENT_TYPE_LATEST

app = Flask(__name__)

# In-memory store for demo tasks
TASKS = [
    {"id": 1, "title": "Build Flask app with /health and /metrics", "done": True}
]

# ---------------------------------------------------------
# Prometheus Metrics (SRE Golden Signals: Traffic, Errors, Latency)
# ---------------------------------------------------------
HTTP_REQUESTS_TOTAL = Counter(
    "http_requests_total",
    "Total number of HTTP requests processed",
    ["method", "endpoint", "http_status"],
)

HTTP_REQUEST_DURATION_SECONDS = Histogram(
    "http_request_duration_seconds",
    "HTTP request latency in seconds",
    ["method", "endpoint"],
)

# Record start time before each request
@app.before_request
def start_timer():
    request.start_time = time.time()

# Record latency & request count after each request (skip /metrics scraping)
@app.after_request
def record_metrics(response):
    if request.path != "/metrics":
        latency = time.time() - getattr(request, "start_time", time.time())
        HTTP_REQUEST_DURATION_SECONDS.labels(
            method=request.method,
            endpoint=request.path,
        ).observe(latency)
        HTTP_REQUESTS_TOTAL.labels(
            method=request.method,
            endpoint=request.path,
            http_status=response.status_code,
        ).inc()
    return response

# ---------------------------------------------------------
# Application Routes
# ---------------------------------------------------------
@app.route("/", methods=["GET"])
def index():
    """Root metadata endpoint."""
    return jsonify({
        "service": "sre-observability-app",
        "status": "running",
        "version": "1.0.0",
        "timestamp_utc": datetime.now(timezone.utc).isoformat(),
    }), 200

@app.route("/health", methods=["GET"])
def health():
    """Liveness health check for Load Balancers, CI/CD, and K8s."""
    return jsonify({"status": "healthy"}), 200

@app.route("/api/tasks", methods=["GET", "POST"])
def manage_tasks():
    """Simple GET/POST task API to generate real traffic."""
    if request.method == "POST":
        data = request.get_json(silent=True) or {}
        title = data.get("title", "").strip()
        if not title:
            return jsonify({"error": "Field 'title' is required"}), 400
        new_task = {"id": len(TASKS) + 1, "title": title, "done": False}
        TASKS.append(new_task)
        return jsonify(new_task), 201
    return jsonify({"count": len(TASKS), "tasks": TASKS}), 200

@app.route("/metrics", methods=["GET"])
def metrics():
    """Exposes metrics in Prometheus text exposition format."""
    return Response(generate_latest(), mimetype=CONTENT_TYPE_LATEST)

if __name__ == "__main__":
    # host="0.0.0.0" binds to all network interfaces (required for Docker & EC2)
    app.run(host="0.0.0.0", port=5000)
