#!/usr/bin/env bash
set -euo pipefail
. /etc/os-release
[[ "$ID" == ubuntu && "$VERSION_ID" == 26.04 ]] || {
  echo '이 스크립트는 Ubuntu 26.04 LTS 실습 머신 전용입니다.' >&2
  exit 1
}
arch=$(dpkg --print-architecture)
case "$arch" in arm64|amd64) ;; *) exit 1 ;; esac

# OrbStack supplies guest DNS separately from systemd-resolved.
if [[ -f /run/systemd/system/service.d/zzz-lxc-service.conf ]] &&
   [[ -e /sys/class/net/eth0 ]]; then
  wait_dir=/etc/systemd/system/systemd-networkd-wait-online.service.d
  sudo install -d -m 0755 "$wait_dir"
  sudo tee "$wait_dir/90-cloud-lab.conf" >/dev/null <<'SYSTEMD'
[Service]
ExecStart=
ExecStart=/usr/lib/systemd/systemd-networkd-wait-online --interface=eth0 --ipv4 --timeout=30
SYSTEMD
  sudo systemctl daemon-reload
fi

sudo apt-get update
sudo env DEBIAN_FRONTEND=noninteractive apt-get install -y \
  apache2 ca-certificates curl git jq nano openssh-server openssl python3-venv

sudo install -d -m 0755 /etc/apt/keyrings
curl -fsSL --retry 3 https://download.docker.com/linux/ubuntu/gpg |
  sudo tee /etc/apt/keyrings/cloud-lab-docker.asc >/dev/null
sudo tee /etc/apt/sources.list.d/cloud-lab-docker.sources >/dev/null <<APT
Types: deb
URIs: https://download.docker.com/linux/ubuntu
Suites: resolute
Components: stable
Architectures: $arch
Signed-By: /etc/apt/keyrings/cloud-lab-docker.asc
APT
sudo apt-get update
sudo env DEBIAN_FRONTEND=noninteractive apt-get install -y \
  docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
sudo systemctl enable --now docker
sudo usermod -aG docker "$USER"
sudo docker version --format '{{.Server.Version}}'
