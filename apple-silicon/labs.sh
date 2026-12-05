#!/usr/bin/env bash
set -euo pipefail
kit=$(cd "$(dirname "$0")" && pwd)
course=${COURSE_SOURCE:-"$HOME/course"}
work="$HOME/lab-results"
profile=cloud-course
mkdir -p "$work"
cd "$work"

url_ready() {
  curl -fsS --max-time 5 --retry 25 --retry-all-errors --retry-delay 2 "$1"
}

kube() { kubectl --context "$profile" "$@"; }

week02() (
  cd "$kit/week02"
  python3 -m venv "$work/paas-venv"
  "$work/paas-venv/bin/pip" install -r requirements.txt
  export PORT=8022
  # Run the same command Heroku reads from the Procfile.
  PATH="$work/paas-venv/bin:$PATH" bash -c "exec $(sed -n 's/^web: //p' Procfile)" &
  local server=$!
  trap 'kill "$server" 2>/dev/null || true' EXIT
  test "$(url_ready "http://127.0.0.1:$PORT/")" = 'Hello from PaaS on Heroku!'
  echo 'W02 HTTP 200: Hello from PaaS on Heroku!'
)

week03() (
  umask 077
  local sshdir="$work/ssh"
  mkdir -p "$sshdir"
  [[ -e "$sshdir/id_ed25519" ]] || ssh-keygen -q -t ed25519 -N '' -f "$sshdir/id_ed25519"
  sudo install -d -m 0755 /run/sshd
  cat > "$sshdir/sshd_config" <<CONFIG
Port 2223
ListenAddress 127.0.0.1
HostKey /etc/ssh/ssh_host_ed25519_key
AuthorizedKeysFile $sshdir/id_ed25519.pub
PasswordAuthentication no
KbdInteractiveAuthentication no
UsePAM yes
PermitRootLogin no
AllowUsers $USER
CONFIG
  sudo /usr/sbin/sshd -t -f "$sshdir/sshd_config"
  sudo systemd-run --unit=cloud-week03-ssh --collect --property=RuntimeMaxSec=120s \
    /usr/sbin/sshd -D -e -f "$sshdir/sshd_config"
  trap 'sudo systemctl stop cloud-week03-ssh.service 2>/dev/null || true' EXIT
  printf '[127.0.0.1]:2223 %s\n' "$(cut -d' ' -f1-2 /etc/ssh/ssh_host_ed25519_key.pub)" > "$sshdir/known_hosts"
  ssh -p 2223 -i "$sshdir/id_ed25519" -o BatchMode=yes -o IdentitiesOnly=yes \
    -o ConnectionAttempts=4 -o StrictHostKeyChecking=yes -o "UserKnownHostsFile=$sshdir/known_hosts" \
    "$USER@127.0.0.1" 'echo "OpenSSH authenticated: $(id -un)"'
  git init -b main git-demo
  printf '%s\n' '# Cloud deployment model lab' > git-demo/README.md
  git -C git-demo add README.md
  if ! git -C git-demo diff --cached --quiet; then
    git -C git-demo -c user.name='Cloud Lab' -c user.email='cloud-lab@example.invalid' \
      commit -m 'Record cloud deployment lab'
  fi
  git init --bare git-remote.git
  git -C git-demo push "$work/git-remote.git" main
  test "$(git -C git-demo rev-parse HEAD)" = "$(git --git-dir=git-remote.git rev-parse refs/heads/main)"
  echo "W03 SSH / git push verified: $(git -C git-demo rev-parse --short HEAD)"
)

week04() {
  sudo install -m 0644 "$course/week04/vagrant-apache/html/index.html" /var/www/html/index.html
  sudo apache2ctl configtest
  sudo systemctl enable --now apache2
  url_ready http://127.0.0.1/ > apache.html
  cmp /var/www/html/index.html apache.html
  echo 'W04 Apache HTTP 200, page matches course index.html'
}

week06() {
  docker version --format 'Docker client={{.Client.Version}} server={{.Server.Version}}'
  docker run --rm hello-world
  mkdir -p "$work/gugudan-image"
  cp "$course/week06/CaaS-gugudan/gugudan.cpp" "$work/gugudan-image/"
  cp "$kit/gugudan.Dockerfile" "$work/gugudan-image/Dockerfile"
  docker build --tag cloud-course/gugudan:v1 "$work/gugudan-image"
  printf '7\nq\n' | docker run --rm -i cloud-course/gugudan:v1 | tee gugudan.txt
  grep -Fx '7 x 9 = 63' gugudan.txt
  docker volume create cloud-course-w06
  docker run --rm -v cloud-course-w06:/lab alpine:3.23 sh -c 'echo volume-ok > /lab/probe'
  test "$(docker run --rm -v cloud-course-w06:/lab alpine:3.23 cat /lab/probe)" = volume-ok
  echo 'W06 Docker image, gugudan, and volume persistence verified'
}

week07_compose() (
  cp -r "$course/week07/html" "$work/w07-html"
  cd "$work"
  # Update the unsupported Postgres 13 tag and bind Nginx to the guest loopback.
  sed -e '/^version:/d' -e 's/postgres:13/postgres:17-alpine/' \
    -e 's/"8080:80"/"127.0.0.1:8077:80"/' -e 's|\./html:|./w07-html:|' \
    "$course/week07/docker-compose.yml" > w07-compose.yaml
  compose() { docker compose -p cloud-week07 -f w07-compose.yaml "$@"; }
  compose up -d --wait
  url_ready http://127.0.0.1:8077/ > compose.html
  cmp w07-html/index.html compose.html
  for _ in {1..30}; do
    if compose exec -T db pg_isready -h 127.0.0.1 -U admin -d myapp; then break; fi
    sleep 1
  done
  test "$(compose exec -T db psql -U admin -d myapp -Atc 'select 7 * 9')" = 63
  test "$(compose exec -T redis redis-cli ping | tr -d '\r')" = PONG
  # Compose can scale Redis without a collision because it publishes no fixed host port.
  compose up -d --scale redis=2 --wait
  test "$(compose ps -q redis | wc -l)" -eq 2
  compose ps
  echo 'W07 Compose: HTTP, SQL, Redis PING, Redis scaling verified'
)

week07_kube() {
  local base_flags=()
  if [[ -f /run/systemd/system/service.d/zzz-lxc-service.conf ]]; then
    # The standard base image's sysfs remount is denied inside OrbStack LXC.
    local base=cloud-course/kicbase-orbstack:v0.0.51
    docker build -t "$base" -f "$kit/kic-orbstack.Dockerfile" "$kit"
    base_flags=(--base-image "$base")
  fi
  minikube -p "$profile" start --driver=docker --container-runtime=containerd \
    --kubernetes-version=v1.37.3 --memory=4096 --cpus=2 \
    "${base_flags[@]}"
  kube wait --for=condition=Ready node/"$profile" --timeout=180s
  kube get nodes
  kube create namespace week07 --dry-run=client -o yaml | kube apply -f -
  kube -n week07 wait --for=create serviceaccount/default --timeout=90s
  sed 's/nginx:1.21/nginx:alpine/g' "$course/week07/my-pod.yaml" | kube -n week07 apply -f -
  sed 's/nginx:1.21/nginx:alpine/g' "$course/week07/complete-app.yaml" | kube -n week07 apply -f -
  kube -n week07 wait pod/web-pod --for=condition=Ready --timeout=180s
  kube -n week07 rollout status deploy/nginx-deployment --timeout=180s
  kube -n week07 scale deploy/nginx-deployment --replicas=2
  kube -n week07 rollout status deploy/nginx-deployment --timeout=180s
  test "$(kube -n week07 get deploy nginx-deployment -o jsonpath='{.status.readyReplicas}')" = 2
  url_ready "http://$(minikube -p "$profile" ip):30080/" > kube-nginx.html
  grep -F 'Welcome to nginx' kube-nginx.html
  echo 'W07 Kubernetes: Pod Ready, Deployment scaled, NodePort HTTP verified'
}

week09() (
  umask 077
  mkdir -p "$work/w09"/{mc,restored,data}
  cp -r "$course/week09/test_files" "$work/w09/"
  cd "$work/w09"

  if [[ ! -s lab.env ]]; then
    printf 'MINIO_ROOT_USER=cloudlab\nMINIO_ROOT_PASSWORD=%s\n' "$(openssl rand -hex 18)" > lab.env
  fi
  if ! systemctl --user is-active --quiet cloud-week09-minio.service; then
    systemd-run --user --unit=cloud-week09-minio --collect \
      --property="EnvironmentFile=$PWD/lab.env" \
      "$HOME/.local/bin/cloud-minio" server "$PWD/data" \
      --address 127.0.0.1:9000 --console-address 127.0.0.1:9001
  fi
  url_ready http://127.0.0.1:9000/minio/health/live
  echo 'MinIO S3 health: HTTP 200'
  url_ready http://127.0.0.1:9001/ > console.html

  mc() { "$HOME/.local/bin/cloud-mc" --config-dir "$PWD/mc" "$@"; }
  . ./lab.env
  mc alias set cloud http://127.0.0.1:9000 "$MINIO_ROOT_USER" "$MINIO_ROOT_PASSWORD" >/dev/null
  mc mb --ignore-existing cloud/storage-lab cloud/storage-backup
  mc version enable cloud/storage-lab
  mc mirror --overwrite ./test_files cloud/storage-lab/source
  mc mirror --overwrite cloud/storage-lab/source ./restored
  diff -qr test_files restored
  mc cp ./test_files/test.txt cloud/storage-lab/versioned.txt
  printf 'week 09 version 2\n' > version2.txt
  mc cp ./version2.txt cloud/storage-lab/versioned.txt
  mc ls --versions cloud/storage-lab/versioned.txt
  mc mirror --overwrite cloud/storage-lab cloud/storage-backup
  mc du cloud/storage-backup
  mc stat cloud/storage-lab/source/data.json
  python3 -m venv "$work/s3-venv"
  "$work/s3-venv/bin/pip" install 'boto3==1.43.0'
  AWS_ACCESS_KEY_ID="$MINIO_ROOT_USER" AWS_SECRET_ACCESS_KEY="$MINIO_ROOT_PASSWORD" \
    "$work/s3-venv/bin/python" - <<'PYCODE'
import json
from pathlib import Path
from urllib.request import urlopen

import boto3

client = boto3.client("s3", endpoint_url="http://127.0.0.1:9000", region_name="us-east-1")
bucket = "storage-lab"
key = "api/check.json"
payload = json.dumps({"week": 9}).encode()
client.put_object(Bucket=bucket, Key=key, Body=payload, ContentType="application/json")
assert client.head_object(Bucket=bucket, Key=key)["ContentType"] == "application/json"
assert client.get_object(Bucket=bucket, Key=key)["Body"].read() == payload
url = client.generate_presigned_url("get_object", Params={"Bucket": bucket, "Key": key}, ExpiresIn=60)
with urlopen(url, timeout=5) as response:
    assert response.read() == payload
assert client.get_object(Bucket=bucket, Key="source/data.json")["Body"].read() == Path("test_files/data.json").read_bytes()
print("S3 API: Put, Head, Get, and presigned URL verified")
PYCODE
  echo 'W09 MinIO: upload, download, byte comparison, versions and backup verified'
)

week10() (
  # Use isolated lab-specific networks and clean up only the named lab containers.
  local net=cloud-w10-public isolated=cloud-w10-isolated
  docker network create "$net"
  trap 'docker rm -f cloud-w10-web cloud-w10-db cloud-w10-isolated-web >/dev/null 2>&1 || true; docker network rm "$net" "$isolated" >/dev/null 2>&1 || true' EXIT
  docker network create --internal "$isolated"
  docker run -d --name cloud-w10-web --network "$net" -p 127.0.0.1:8010:80 nginx:alpine
  docker run -d --name cloud-w10-db --network "$net" redis:7-alpine
  docker run -d --name cloud-w10-isolated-web --network "$isolated" nginx:alpine
  url_ready http://127.0.0.1:8010/ > w10-web.html
  docker run --rm --network "$net" alpine:3.23 wget -qO /dev/null http://cloud-w10-web:80
  test "$(docker run --rm --network "$net" redis:7-alpine redis-cli -h cloud-w10-db ping | tr -d '\r')" = PONG
  docker run --rm --network "$isolated" alpine:3.23 wget -qO /dev/null http://cloud-w10-isolated-web
  local private_ip
  private_ip=$(docker inspect -f '{{range .NetworkSettings.Networks}}{{.IPAddress}}{{end}}' cloud-w10-isolated-web)
  if docker run --rm --network "$net" alpine:3.23 wget -T 3 -qO /dev/null "http://$private_ip"; then
    echo 'Unexpected cross-network HTTP connectivity' >&2
    exit 1
  fi
  if [[ -n "$(docker port cloud-w10-db)" ]]; then echo 'DB port unexpectedly published' >&2; exit 1; fi
  echo 'W10 Docker bridge: DNS and HTTP within the network; isolated HTTP blocked; DB port unpublished'
)

case "${1:-}" in
  02) week02 ;;
  03) week03 ;;
  04) week04 ;;
  06) week06 ;;
  07-compose) week07_compose ;;
  07-kube) week07_kube ;;
  09) week09 ;;
  10) week10 ;;
  *) echo '사용법: labs.sh 02|03|04|06|07-compose|07-kube|09|10' >&2; exit 2 ;;
esac
