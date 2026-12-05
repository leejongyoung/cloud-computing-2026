#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
work="$HOME/lab-results/week14"
mkdir -p "$work"
profile=cloud-course

ready() { curl -fsS --retry 25 --retry-all-errors --retry-delay 2 --max-time 5 "$1"; }
kube() { kubectl --context "$profile" -n week14 "$@"; }

up_compose() (
  umask 077
  if [[ ! -s "$work/compose.env" ]]; then
    printf 'CLOUD_PG_PASSWORD=%s\nCLOUD_GRAFANA_PASSWORD=%s\n' \
      "$(openssl rand -hex 18)" "$(openssl rand -hex 18)" > "$work/compose.env"
  fi
  . "$work/compose.env"
  compose() { docker compose -p cloud-week14 --env-file "$work/compose.env" "$@"; }
  compose up -d --build --wait
  compose ps
  ready http://127.0.0.1:5000/health | jq -e '.status == "healthy"'
  ready http://127.0.0.1:5000/api/hello | jq -e '.message == "Hello, Cloud Computing!"'
  curl -fsS http://127.0.0.1:5000/api/process --json '{"week":14}' | jq -e '.result == "processed" and .data.week == 14'
  for _ in {1..30}; do
    if compose exec -T db pg_isready -h 127.0.0.1 -U lab -d myapp; then break; fi
    sleep 1
  done
  test "$(compose exec -T db psql -U lab -d myapp -Atc 'select 14')" = 14
  test "$(compose exec -T redis redis-cli ping | tr -d '\r')" = PONG
  ready http://127.0.0.1:9090/-/ready

  # Seed and then send requests across multiple scrape intervals.
  for _ in {1..15}; do
    curl -fsS http://127.0.0.1:5000/api/hello > /dev/null
    test "$(curl -sS -o /dev/null -w '%{http_code}' http://127.0.0.1:5000/error)" = 500
    sleep 1
  done
  curl -fsS http://127.0.0.1:5000/metrics > "$work/flask-metrics.txt"
  grep -E '^flask_requests_total.*status="500"|^flask_active_requests ' "$work/flask-metrics.txt"
  curl -fsS -G http://127.0.0.1:9090/api/v1/query \
    --data-urlencode 'query=up{job="flask-app"}' |
    jq -e '.data.result[0].value[1] == "1"'
  curl -fsS -G http://127.0.0.1:9090/api/v1/query \
    --data-urlencode 'query=sum(rate(flask_requests_total{status=~"5.."}[5m]))' |
    tee "$work/prometheus-5xx.json" | jq -e '(.data.result[0].value[1] | tonumber) > 0'

  ready http://127.0.0.1:3000/api/health | jq -e '.database == "ok"'
  # Keep credentials out of the process arguments and verification logs.
  grafana() {
    curl -fsS --config - "$1" <<< "user = \"admin:$CLOUD_GRAFANA_PASSWORD\""
  }
  grafana http://127.0.0.1:3000/api/datasources/uid/cloud-prometheus/health |
    jq -e '.status == "OK"'
  grafana http://127.0.0.1:3000/api/dashboards/uid/cloud-week14 |
    tee "$work/grafana-dashboard.json" | jq -e '.dashboard.panels | length == 3'
  echo 'W14 Compose: Flask HTTP, SQL, Redis, Prometheus metrics and Grafana dashboard verified'
)

up_kube() {
  minikube -p "$profile" image load --overwrite=true cloud-course/flask:v1
  kubectl --context "$profile" create namespace week14 --dry-run=client -o yaml |
    kubectl --context "$profile" apply -f -
  kube apply -f k8s.yaml
  kube rollout status deploy/flask-app --timeout=180s
  test "$(kube get deploy flask-app -o jsonpath='{.status.readyReplicas}')" = 3
  kube get pods,svc
  local endpoint="http://$(minikube -p "$profile" ip):30500"
  ready "$endpoint/api/hello" | jq -e '.message == "Hello, Cloud Computing!"'
  ready "$endpoint/ready" | jq -e '.status == "ready"'
  echo 'W14 Kubernetes: 3 ready replicas, readiness/liveness and NodePort HTTP verified'
}

case "${1:-}" in
  compose) up_compose ;;
  kube) up_kube ;;
  *) echo '사용법: week14/run.sh compose|kube' >&2; exit 2 ;;
esac
