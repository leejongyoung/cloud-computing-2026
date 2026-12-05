from time import perf_counter, sleep, time

from flask import Flask, Response, g, jsonify, request
from prometheus_client import CONTENT_TYPE_LATEST, Counter, Gauge, Histogram, generate_latest

app = Flask(__name__)
requests_total = Counter("flask_requests_total", "HTTP requests", ["method", "endpoint", "status"])
duration = Histogram("flask_request_duration_seconds", "Request duration", ["method", "endpoint"])
active = Gauge("flask_active_requests", "In-flight application requests")


@app.before_request
def start_request():
    if request.endpoint != "metrics":
        g.started_at = perf_counter()
        active.inc()


@app.after_request
def count_request(response):
    if hasattr(g, "started_at"):
        endpoint = request.endpoint or "unknown"
        requests_total.labels(request.method, endpoint, response.status_code).inc()
        duration.labels(request.method, endpoint).observe(perf_counter() - g.started_at)
    return response


@app.teardown_request
def finish_request(_error):
    if hasattr(g, "started_at"):
        active.dec()


@app.get("/api/hello")
def hello():
    return jsonify(message="Hello, Cloud Computing!", timestamp=time())


@app.post("/api/process")
def process():
    data = request.get_json()
    sleep(0.5)
    return jsonify(result="processed", data=data)


@app.get("/health")
def health():
    return jsonify(status="healthy")


@app.get("/ready")
def ready():
    return jsonify(status="ready")


@app.get("/metrics")
def metrics():
    return Response(generate_latest(), content_type=CONTENT_TYPE_LATEST)


@app.get("/error")
def error():
    return jsonify(error="Simulated error"), 500
