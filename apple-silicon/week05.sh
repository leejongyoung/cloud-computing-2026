#!/usr/bin/env bash
set -euo pipefail
. /etc/os-release
test "$VERSION_ID" = 26.04
sudo apt-get update
sudo apt-get install -y nano
printf '%s\n' 'Hello~ IaaS: Provisioned!' > "$HOME/hello.txt"
cat "$HOME/hello.txt"
nano --version | sed -n '1p'
printf 'CPU quota: '; cat /sys/fs/cgroup/cpu.max
printf 'Memory cap (bytes): '; cat /sys/fs/cgroup/memory.max
