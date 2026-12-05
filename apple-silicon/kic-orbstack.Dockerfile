FROM gcr.io/k8s-minikube/kicbase:v0.0.51

# LXC denies a superblock remount of sysfs. Set the same read-only flag
# on a bind mount inside the Kubernetes node's mount namespace instead.
RUN set -eu; \
    grep -F 'if ! mount -o remount,ro /sys; then' /usr/local/bin/entrypoint; \
    sed -i 's|if ! mount -o remount,ro /sys; then|if ! (mount --rbind /sys /sys \&\& mount -o remount,bind,ro /sys); then|' /usr/local/bin/entrypoint

# OrbStack does not expose the shared kernel log to the lab machine.
# Supply an empty input to kubelet's kernel OOM event reader at each boot.
RUN printf '%s\n' 'L /dev/kmsg - - - - /dev/null' > /etc/tmpfiles.d/cloud-lab-kmsg.conf

# Containerd's existing rootless option avoids requesting negative OOM scores
# for nested Pods. Reapply it after Minikube generates its containerd settings.
RUN install -d /etc/systemd/system/containerd.service.d && \
    printf '[Service]\n%s\n' 'ExecStartPre=/usr/bin/sed -i -E "s/^ *restrict_oom_score_adj = .*/restrict_oom_score_adj = true/" /etc/containerd/config.toml' \
      > /etc/systemd/system/containerd.service.d/95-cloud-lab-oom.conf

# OrbStack's kernel rejects the tmpfs "noswap" option that kubelet adds to
# projected volumes, leaving Pods in ContainerCreating. Drop only that option.
RUN printf '%s\n' \
      '#!/bin/bash' \
      'args=("$@"); tmpfs=false' \
      'for ((i=0; i+1<${#args[@]}; i++)); do' \
      '  [[ "${args[i]}" != -t || "${args[i+1]}" != tmpfs ]] || tmpfs=true' \
      'done' \
      'if ! "$tmpfs"; then exec /usr/bin/mount "$@"; fi' \
      'result=()' \
      'for ((i=0; i<${#args[@]}; i++)); do' \
      '  if [[ "${args[i]}" != -o ]] || (( i+1 >= ${#args[@]} )); then' \
      '    result+=("${args[i]}"); continue' \
      '  fi' \
      '  ((i+=1)); kept=()' \
      '  IFS=, read -ra options <<< "${args[i]}"' \
      '  for option in "${options[@]}"; do' \
      '    [[ "$option" == noswap ]] || kept+=("$option")' \
      '  done' \
      '  if (( ${#kept[@]} )); then result+=(-o "$(IFS=,; echo "${kept[*]}")"); fi' \
      'done' \
      'exec /usr/bin/mount "${result[@]}"' > /usr/local/sbin/mount && chmod +x /usr/local/sbin/mount
