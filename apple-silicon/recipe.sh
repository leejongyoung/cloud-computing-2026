#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
machine=cloud-course-2604
w05=cloud-course-w05
source_commit=f0b545753bfb6b034d1b710d455ce1024057869c
sources=https://github.com/leejongyoung/cloud_computing_2025.git

guest() { orb -m "$machine" -u lab -w /home/lab "$@"; }
machine_exists() { orb list | awk -v name="$1" '$1 == name { found=1 } END { exit !found }'; }

case "${1:-}" in
  setup)
    if ! machine_exists "$machine"; then
      orb create --isolated --user lab --memory 8G --cpus 4 --disk 65G ubuntu:resolute "$machine"
    fi
    guest bash -s < setup.sh
    guest bash -c '
      set -e
      if [[ ! -d course/.git ]]; then
        git clone --no-checkout "$1" course
      fi
      [[ "$(git -C course remote get-url origin)" == "$1" ]]
      git -C course switch --detach "$2"
    ' _ "$sources" "$source_commit"
    ./recipe.sh sync
    guest bash lab-kit/tools.sh kubernetes
    guest bash lab-kit/tools.sh faas
    guest bash lab-kit/tools.sh minio
    ;;
  sync)
    COPYFILE_DISABLE=1 tar --no-mac-metadata --no-xattrs -cf - labs.sh tools.sh gugudan.Dockerfile kic-orbstack.Dockerfile week02 faas week14 |
      guest bash -c 'mkdir -p lab-kit && tar -C lab-kit -xf -'
    ;;
  05)
    if ! machine_exists "$w05"; then
      orb create --isolated --user lab --memory 1G --cpus 1 --disk 8G ubuntu:resolute "$w05"
    fi
    orb -m "$w05" -u lab -w /home/lab bash -s < week05.sh
    orb stop "$w05"
    orb start "$w05"
    orb -m "$w05" -u lab -w /home/lab cat hello.txt
    orb stop "$w05"
    ;;
  02|03|04|06|07-compose|07-kube|09|10)
    guest bash lab-kit/labs.sh "$1"
    ;;
  faas-build)
    guest bash lab-kit/faas/run.sh build
    ;;
  11|12)
    guest bash lab-kit/faas/run.sh "$1"
    ;;
  14-compose|14-kube)
    guest bash lab-kit/week14/run.sh "${1#14-}"
    ;;
  *)
    echo '사용법: ./recipe.sh setup|sync|02|03|04|05|06|07-compose|07-kube|09|10|faas-build|11|12|14-compose|14-kube' >&2
    exit 2
    ;;
esac
