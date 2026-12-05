# 12주차 · Helm과 OpenFaaS 계산기 함수

**Mac**에서 [11주차](week11.md) 설치를 마치고 실행한다.

```bash
./recipe.sh 12
```

**Ubuntu**에서 기존 OpenFaaS CE 릴리스를 Helm으로 재적용한 명령이다.

```bash
helm repo add openfaas https://openfaas.github.io/faas-netes/ --force-update
helm --kube-context cloud-course upgrade --install openfaas openfaas/openfaas \
  --namespace openfaas --version 15.0.18 --reuse-values \
  --set openfaasPro=false --set serviceType=ClusterIP --wait --timeout=6m
kubectl --context cloud-course -n openfaas rollout status deployment/gateway --timeout=180s
```

[계산기 함수](faas/calculator.js)는 [배포 스크립트](faas/run.sh)가 빌드한 로컬 이미지를 사용한다. 스크립트의 배포와 확인 명령은 다음과 같다. `calculator.deploy.yml`은 스크립트가 실제 Minikube 게이트웨이 주소로 생성한다.

```bash
cd ~/lab-results/openfaas
docker push localhost:5500/cloud/calculator:v1
faas-cli deploy -f calculator.deploy.yml
kubectl --context cloud-course -n openfaas-fn rollout status deployment/calculator --timeout=240s
```

8111 포트 포워딩 중 다른 Ubuntu 셸에서 HTTP로 호출했다.

```bash
curl -fsS --json '{"operation":"add","a":5,"b":7}' http://127.0.0.1:8111/function/calculator
curl -fsS --json '{"operation":"multiply","a":6,"b":7}' http://127.0.0.1:8111/function/calculator
curl -fsS --json '{"operation":"divide","a":42,"b":7}' http://127.0.0.1:8111/function/calculator
curl -sS -o division-error.json -w '%{http_code}\n' \
  --json '{"operation":"divide","a":1,"b":0}' http://127.0.0.1:8111/function/calculator
```

각 결과는 `12`, `42`, `6`, 마지막 요청은 HTTP 400이었다. `hello`와 `calculator`는 둘 다 `1/1`로 확인했다. 함수 생성 시 `stack.yaml already exists`가 나온 경우 두 번째 함수에 `faas-cli new calculator --lang node22 --append stack.yaml`을 사용했다.

## 이미지 pull 문제 해결

| 증상 | 원인과 조치 |
| --- | --- |
| 노드에서 `172.17.0.1:5500`에 연결 실패 | 주소가 Ubuntu의 기본 Docker bridge 게이트웨이였다. `docker network inspect cloud-course`에서 Minikube 노드가 실제로 속한 네트워크의 게이트웨이를 구해 그 주소로 레지스트리를 게시했다. |
| `http: server gave HTTP response to HTTPS client`와 `ImagePullBackOff` | 노드가 새 레지스트리 주소에 기본 HTTPS를 사용했다. containerd의 `certs.d/<게이트웨이>:5500/hosts.toml`에 해당 주소만 HTTP pull 대상으로 등록했다. |
| 로컬 빌드 이미지를 Gateway가 찾지 못함 | OpenFaaS CE 함수는 이미지를 항상 pull한다. Ubuntu Docker가 레지스트리에 push하고, 함수 매니페스트의 이미지 주소를 Minikube 노드에서 실제 접근할 수 있는 주소로 지정했다. |

```bash
bridge=$(docker network inspect cloud-course --format '{{(index .IPAM.Config 0).Gateway}}')
curl -fsS http://127.0.0.1:5500/v2/
minikube -p cloud-course ssh -- "curl -fsS --max-time 5 http://$bridge:5500/v2/"
kubectl --context cloud-course -n openfaas-fn get events --sort-by=.lastTimestamp
```

[OpenFaaS CE 이미지 풀 정책](https://docs.openfaas.com/openfaas-pro/comparison/)
