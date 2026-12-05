# 7주차 · Docker Compose와 Minikube

**Mac**

```bash
./recipe.sh 07-compose
./recipe.sh 07-kube
```

## Compose

[원본 Compose 파일](../week07/docker-compose.yml)에서 PostgreSQL 태그를 `17-alpine`으로 바꾸고 Nginx를 Ubuntu의 `127.0.0.1:8077`에 바인딩했다. 생성된 파일은 `~/lab-results/w07-compose.yaml`이다.

**Ubuntu**

```bash
cd ~/lab-results
compose() { docker compose -p cloud-week07 -f w07-compose.yaml "$@"; }
compose up -d --wait
curl -fsS http://127.0.0.1:8077/ > compose.html
cmp w07-html/index.html compose.html
compose exec -T db pg_isready -h 127.0.0.1 -U admin -d myapp
compose exec -T db psql -U admin -d myapp -Atc 'select 7 * 9'
compose exec -T redis redis-cli ping
compose up -d --scale redis=2 --wait
compose ps
```

HTTP 200, SQL 결과 `63`, Redis `PONG`, Redis 컨테이너 2개를 확인했다. 고정 호스트 포트를 공유해야 하는 Nginx 대신 호스트 포트를 게시하지 않는 Redis를 스케일링했다.

## Kubernetes

**Ubuntu**에서 Docker 드라이버와 containerd로 Minikube를 시작했다. OrbStack에서는 [보정한 베이스 이미지](kic-orbstack.Dockerfile)를 사용한다.

```bash
docker build -t cloud-course/kicbase-orbstack:v0.0.51 \
  -f ~/lab-kit/kic-orbstack.Dockerfile ~/lab-kit
minikube -p cloud-course start --driver=docker --container-runtime=containerd \
  --kubernetes-version=v1.37.3 --memory=4096 --cpus=2 \
  --base-image cloud-course/kicbase-orbstack:v0.0.51

kube() { kubectl --context cloud-course "$@"; }
kube wait --for=condition=Ready node/cloud-course --timeout=180s
kube create namespace week07 --dry-run=client -o yaml | kube apply -f -
kube -n week07 wait --for=create serviceaccount/default --timeout=90s
sed 's/nginx:1.21/nginx:alpine/g' ~/course/week07/my-pod.yaml | kube -n week07 apply -f -
sed 's/nginx:1.21/nginx:alpine/g' ~/course/week07/complete-app.yaml | kube -n week07 apply -f -
kube -n week07 wait pod/web-pod --for=condition=Ready --timeout=180s
kube -n week07 rollout status deploy/nginx-deployment --timeout=180s
kube -n week07 scale deploy/nginx-deployment --replicas=2
kube -n week07 rollout status deploy/nginx-deployment --timeout=180s
curl -fsS --retry 25 --retry-all-errors --retry-delay 2 "http://$(minikube -p cloud-course ip):30080/"
```

`web-pod`은 Ready, Deployment는 3개에서 2개로 조정한 뒤 `2/2`였다. NodePort 30080에서 `Welcome to nginx!`를 확인했다.

## 실제 장애와 조치

| 증상 | 원인과 조치 |
| --- | --- |
| ARM64 베이스 이미지와 프리로드 다운로드 정체 | 공식 배포본을 구간별로 다시 받은 뒤 전체 SHA-256을 대조했다. 베이스 이미지는 `docker load`, 프리로드와 kubeadm·kubelet은 Minikube의 해당 버전 캐시를 사용했다. |
| `mount: /sys: permission denied`로 노드 종료 | OrbStack의 LXC 안에서 sysfs를 직접 remount할 수 없었다. 노드 안에서 `mount --rbind /sys /sys` 후 상위 bind mount만 읽기 전용으로 바꿨다. 재귀 bind로 하위 cgroup v2 마운트를 보존했다. |
| `open /dev/kmsg: no such file or directory` | OrbStack 게스트에서 커널 메시지 장치를 제공하지 않았다. 노드에서 장치가 없을 때만 입력을 `/dev/null`로 연결했다. 이 환경에서 kubelet의 커널 OOM 이벤트는 수집하지 못한다. |
| Pod sandbox 생성 중 `oom_score_adj: Permission denied` | 노드 containerd에 `restrict_oom_score_adj = true`를 적용했다. Minikube가 설정을 다시 작성해도 systemd의 `ExecStartPre`에서 값을 복구한다. |
| kube-system Pod의 `FailedMount`, 노드가 NotReady | kubelet이 투영 볼륨에 넣는 tmpfs `noswap` 옵션을 OrbStack 커널이 거부했다. 보정한 노드 이미지에서 tmpfs를 마운트할 때만 해당 옵션을 제외했다. 실습 노드에서는 메모리 볼륨이 스왑되지 않는다는 보장이 없다. |
| `serviceaccount "default" not found` | 네임스페이스 생성 직후에는 컨트롤러가 아직 기본 서비스 계정을 만들지 않았다. Pod 적용 전에 `kubectl wait --for=create serviceaccount/default`를 실행했다. |

```bash
minikube -p cloud-course status
kubectl --context cloud-course get nodes,pods -A
kubectl --context cloud-course -n kube-system get events --field-selector type=Warning
docker logs --tail 40 cloud-course
docker exec cloud-course journalctl -u kubelet --no-pager -n 35
docker exec cloud-course journalctl -u containerd --no-pager -n 35
```

[Minikube Docker 드라이버](https://minikube.sigs.k8s.io/docs/drivers/docker/) · [Kubernetes 노드 스왑 설계](https://github.com/kubernetes/enhancements/tree/master/keps/sig-node/2400-node-swap)
