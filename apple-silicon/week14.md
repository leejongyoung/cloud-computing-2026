# 14주차 · Flask 배포와 관측

**Mac**

```bash
./recipe.sh 14-compose
./recipe.sh 14-kube
```

## Compose와 모니터링

[Compose 정의](week14/compose.yaml), [Flask 앱](week14/app/app.py), [Prometheus 설정](week14/prometheus.yml), [Grafana 대시보드](week14/grafana/dashboards/week14.json)를 사용했다. [run.sh](week14/run.sh)가 Ubuntu에 실습용 환경 파일과 비밀번호를 생성한다.

**Ubuntu**에서 실행한 검증 명령의 일부다.

```bash
cd ~/lab-kit/week14
docker compose -p cloud-week14 --env-file ~/lab-results/week14/compose.env up -d --build --wait
docker compose -p cloud-week14 --env-file ~/lab-results/week14/compose.env ps
curl -fsS http://127.0.0.1:5000/health
curl -fsS http://127.0.0.1:5000/api/hello
curl -fsS http://127.0.0.1:5000/api/process --json '{"week":14}'
curl -sS -o /dev/null -w '%{http_code}\n' http://127.0.0.1:5000/error
curl -fsS -G http://127.0.0.1:9090/api/v1/query --data-urlencode 'query=up{job="flask-app"}'
curl -fsS -G http://127.0.0.1:9090/api/v1/query \
  --data-urlencode 'query=sum(rate(flask_requests_total{status=~"5.."}[5m]))'
curl -fsS http://127.0.0.1:3000/api/health
```

`/health`와 `/api/hello`는 HTTP 200, `/error`는 의도한 500을 반환했다. PostgreSQL은 SQL, Redis는 `PING`으로 확인했다. Prometheus는 Flask의 `/metrics`를 수집해 `up=1`과 0보다 큰 5xx 요청률을 반환했다. Grafana API에서 Prometheus 데이터 소스 연결과 패널 3개를 확인했다.

| 패널 | PromQL |
| --- | --- |
| 요청률 | `sum(rate(flask_requests_total[5m]))` |
| 5xx 응답 비율 (%) | `100 * sum(rate(flask_requests_total{status=~"5.."}[5m])) / clamp_min(sum(rate(flask_requests_total[5m])), 1e-9)` |
| 처리 중 요청 수 | `flask_active_requests` |

Mac에서 로컬 포트 전달이 활성 상태면 [Grafana 대시보드](http://127.0.0.1:3000/d/cloud-week14)를 연다. 계정은 `admin`이고 Ubuntu의 `~/lab-results/week14/compose.env`에 실습 비밀번호가 있다.

## Minikube 배포

**Ubuntu**

```bash
cd ~/lab-kit/week14
minikube -p cloud-course image load --overwrite=true cloud-course/flask:v1
kubectl --context cloud-course create namespace week14 --dry-run=client -o yaml |
  kubectl --context cloud-course apply -f -
kubectl --context cloud-course -n week14 apply -f k8s.yaml
kubectl --context cloud-course -n week14 rollout status deploy/flask-app --timeout=180s
kubectl --context cloud-course -n week14 get pods,svc
curl -fsS --retry 25 --retry-all-errors --retry-delay 2 \
  "http://$(minikube -p cloud-course ip):30500/api/hello"
```

Flask Deployment의 복제본이 `3/3`이었고, NodePort 30500에서 `/api/hello`와 `/ready`가 성공했다. [Kubernetes 매니페스트](week14/k8s.yaml)의 readiness는 `/ready`, liveness는 `/health`를 검사한다.

## 문제 해결

| 증상 | 원인과 조치 |
| --- | --- |
| Grafana 시작 실패, `._course.yaml`의 YAML 제어 문자 오류 | macOS가 tar에 포함한 AppleDouble 메타데이터를 Grafana가 읽었다. 복사할 때 `--no-mac-metadata --no-xattrs`를 사용하고 게스트에 이미 생성된 실습용 `._*` 파일을 지웠다. |
| 원본의 `db:5432` 수집 설정 | 원본의 `db:5432`는 PostgreSQL 프로토콜 포트다. Prometheus는 Compose Flask의 HTTP `/metrics`를 수집하고, DB는 SQL로 확인했다. |
| 첫 NodePort 요청의 `curl: (7)` | 서비스 배포 직후 포트가 준비될 때까지 재시도했다. Kubernetes Flask는 NodePort와 probe로 확인했고, 이 실습의 Grafana에는 Compose Flask 지표를 연결했다. |

14주차 실행 상태를 나중에 확인할 때는 `docker compose … ps`, `kubectl --context cloud-course -n week14 get pods,svc`, `minikube -p cloud-course status`를 사용한다.
