#!/usr/bin/env bash
set -euo pipefail
kit=$(cd "$(dirname "$0")" && pwd)
work="$HOME/lab-results/openfaas"
mkdir -p "$work"
cd "$work"
profile=cloud-course
gateway=http://127.0.0.1:8111
chart=15.0.18

kube() { kubectl --context "$profile" "$@"; }
ready() { curl -fsS --retry 30 --retry-all-errors --retry-delay 2 --max-time 5 "$1"; }

images() {
  if [[ ! -f template/node22/Dockerfile ]]; then
    faas-cli template store pull node22
  fi
  for name in hello calculator; do
    if [[ ! -d "$name" ]]; then
      local args=()
      [[ ! -f stack.yaml ]] || args+=(--append stack.yaml)
      faas-cli new "$name" --lang node22 "${args[@]}"
    fi
    cp "$kit/$name.js" "$name/handler.js"
    cat > "$name.yml" <<STACK
version: 1.0
provider:
  name: openfaas
  gateway: $gateway
functions:
  $name:
    lang: node22
    handler: ./$name
    image: localhost:5500/cloud/$name:v1
STACK
    faas-cli build -f "$name.yml"
  done
}

install_faas() {
  if [[ "$1" == arkade ]]; then
    # Arkade spawns its own kubectl. Run only against the dedicated lab profile.
    test "$(kubectl config current-context)" = "$profile"
    arkade install openfaas-ce --set serviceType=ClusterIP --wait
  else
    for ns in openfaas openfaas-fn; do
      kube create namespace "$ns" --dry-run=client -o yaml | kube apply -f -
    done
    helm repo add openfaas https://openfaas.github.io/faas-netes/ --force-update
    helm --kube-context "$profile" upgrade --install openfaas openfaas/openfaas \
      --namespace openfaas --version "$chart" --reuse-values \
      --set openfaasPro=false --set serviceType=ClusterIP --wait --timeout=6m
  fi
  kube -n openfaas rollout status deployment/gateway --timeout=180s
  kube -n openfaas get pods
}

registry() {
  if docker container inspect cloud-faas-registry >/dev/null 2>&1 &&
    ! docker port cloud-faas-registry 5000/tcp | grep -qF "$bridge:5500"; then
    # 노드가 속한 네트워크 게이트웨이에 게시되지 않은 레지스트리는 다시 만든다(저장 볼륨은 유지)
    docker rm -f cloud-faas-registry
  fi
  if ! docker container inspect cloud-faas-registry >/dev/null 2>&1; then
    docker volume create cloud-faas-registry-data
    docker run -d --name cloud-faas-registry \
      -p 127.0.0.1:5500:5000 -p "$bridge:5500:5000" \
      -v cloud-faas-registry-data:/var/lib/registry registry:3
  else
    docker start cloud-faas-registry
  fi
  ready http://localhost:5500/v2/ > /dev/null
  minikube -p "$profile" ssh -- "curl -fsS --max-time 5 http://$bridge:5500/v2/"
  # Containerd reloads per-registry hosts.toml files on the next pull.
  # Allow HTTP only for the registry published on this lab network's gateway.
  docker exec -i "$profile" sh -c '
    set -eu
    dir="/etc/containerd/certs.d/$1"
    install -d "$dir"
    cat > "$dir/hosts.toml"
  ' _ "$bridge:5500" <<REGISTRY
server = "http://$bridge:5500"

[host."http://$bridge:5500"]
  capabilities = ["pull", "resolve"]
REGISTRY
}

deploy_function() (
  local name=$1 bridge
  bridge=$(docker network inspect "$profile" --format '{{(index .IPAM.Config 0).Gateway}}')
  registry
  docker push "localhost:5500/cloud/$name:v1"
  sed "s|localhost:5500|$bridge:5500|" "$name.yml" > "$name.deploy.yml"

  kube -n openfaas port-forward svc/gateway 8111:8080 > "$work/gateway.log" 2>&1 &
  local forward=$!
  trap 'kill "$forward" 2>/dev/null || true' EXIT
  ready "$gateway/healthz" > /dev/null
  kube -n openfaas get secret basic-auth -o 'jsonpath={.data.basic-auth-password}' |
    base64 -d | faas-cli login --gateway "$gateway" --username admin --password-stdin
  faas-cli deploy -f "$name.deploy.yml"
  kube -n openfaas-fn rollout status "deployment/$name" --timeout=240s

  if [[ "$name" == hello ]]; then
    printf 'Ubuntu' | faas-cli invoke hello --content-type text/plain --gateway "$gateway" |
      jq -e '.message == "안녕하세요, Ubuntu님!"'
    curl -fsS -H 'Content-Type: text/plain' --data 'Cloud' "$gateway/function/hello" |
      jq -e '.message == "안녕하세요, Cloud님!"'
  else
    curl -fsS --json '{"operation":"add","a":5,"b":7}' "$gateway/function/calculator" |
      jq -e '.result == 12'
    curl -fsS --json '{"operation":"multiply","a":6,"b":7}' "$gateway/function/calculator" |
      jq -e '.result == 42'
    curl -fsS --json '{"operation":"divide","a":42,"b":7}' "$gateway/function/calculator" |
      jq -e '.result == 6'
    test "$(curl -sS -o "$work/division-error.json" -w '%{http_code}' \
      --json '{"operation":"divide","a":1,"b":0}' "$gateway/function/calculator")" = 400
  fi
  faas-cli list --gateway "$gateway"
  kube -n openfaas-fn get pods
  kube -n openfaas-fn logs "deployment/$name" --tail=5
  echo "OpenFaaS $name: registry push, function rollout and invocation verified"
)

case "${1:-}" in
  build) images ;;
  11) install_faas arkade; deploy_function hello ;;
  12) install_faas helm; deploy_function calculator ;;
  *) echo '사용법: faas/run.sh build|11|12' >&2; exit 2 ;;
esac
