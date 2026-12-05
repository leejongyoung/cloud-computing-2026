#!/usr/bin/env bash
set -euo pipefail
arch=$(dpkg --print-architecture)
case "$arch" in
  arm64) faas_asset=faas-cli-arm64; arkade_asset=arkade-arm64 ;;
  amd64) faas_asset=faas-cli; arkade_asset=arkade ;;
  *) exit 1 ;;
esac
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
cd "$tmp"

fetch() { curl -fsSL --retry 3 --connect-timeout 15 "$1" -o "$2"; }
checked() {
  local url=$1 file=$2 suffix=${3:-sha256} checksum
  fetch "$url" "$file"
  fetch "$url.$suffix" "$file.sha256"
  read -r checksum _ < "$file.sha256" || [[ -n "$checksum" ]]
  printf '%s  %s\n' "$checksum" "$file" | sha256sum -c -
}

case "${1:-kubernetes}" in
  kubernetes)
    checked "https://storage.googleapis.com/minikube/releases/v1.39.0/minikube-linux-$arch" minikube
    checked "https://dl.k8s.io/release/v1.37.3/bin/linux/$arch/kubectl" kubectl
    sudo install -m 0755 minikube kubectl /usr/local/bin/
    ;;
  faas)
    checked "https://get.helm.sh/helm-v3.22.1-linux-$arch.tar.gz" helm.tar.gz
    tar -xf helm.tar.gz "linux-$arch/helm"
    checked "https://github.com/openfaas/faas-cli/releases/download/0.18.18/$faas_asset" faas-cli
    checked "https://github.com/alexellis/arkade/releases/download/0.12.1/$arkade_asset" arkade
    sudo install -m 0755 "linux-$arch/helm" faas-cli arkade /usr/local/bin/
    ;;
  minio)
    server=RELEASE.2025-09-07T16-13-09Z
    client=RELEASE.2025-08-13T08-35-41Z
    checked "https://github.com/minio/minio/releases/download/$server/minio.linux-$arch.$server" minio sha256sum
    checked "https://github.com/minio/mc/releases/download/$client/mc.linux-$arch.$client" mc sha256sum
    install -d "$HOME/.local/bin"
    install -m 0755 minio "$HOME/.local/bin/cloud-minio"
    install -m 0755 mc "$HOME/.local/bin/cloud-mc"
    ;;
  *) echo '사용법: tools.sh kubernetes|faas|minio' >&2; exit 2 ;;
esac
