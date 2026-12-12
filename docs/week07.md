# 7주차 · Docker Compose와 Kubernetes

[목차](README.md) · [← 6주차](week06.md) · [8주차 →](week08.md) · [시험 대비 요약](exam-review.md)

> 교안: `week07.pdf` · 실습 기록: [apple-silicon/week07.md](../apple-silicon/week07.md)

## Docker Compose

여러 컨테이너로 구성된 앱을 **정의하고 실행**하는 도구. 현대 앱은 웹 서버·DB·캐시(Redis)·메시지 큐·로드 밸런서 등 여러 서비스의 조합이라 각각 따로 관리하기 번거롭다.

`docker-compose.yml`의 구성:

| 최상위 키 | 역할 |
| --- | --- |
| `services` | 앱을 이루는 컨테이너 정의 |
| `volumes` | 데이터 영속성용 볼륨 정의 |
| `networks` | 서비스 간 통신용 네트워크 정의 |

서비스 옵션: `image`(사용할 이미지), `build`(Dockerfile로 빌드), `ports`(포트 매핑), `environment`(환경 변수), `depends_on`(의존 관계), `volumes`(볼륨 마운트).

**워크플로**
- 개발: 서비스 정의 → 전체 한 번에 실행 → 개발·테스트(코드 변경 실시간 반영) → 서비스별 로그로 디버깅
- 운영: 환경별 설정 분리 → 스케일링(서비스별 인스턴스 수) → 무중단 업데이트 → 상태·성능 모니터링

### Compose의 한계

| 영역 | 한계 |
| --- | --- |
| 단일 호스트 | 한 서버에서만 실행(확장 제한), 호스트가 죽으면 앱 전체 중단(고가용성 없음), 서버 한 대의 CPU·메모리 한계 |
| 운영 | 컨테이너 장애 시 **수동 복구**, 외부 LB 없이 트래픽 분산 어려움, 롤링 업데이트·카나리 같은 고급 배포 전략 없음 |
| 관측 | 기본 로그 정도의 제한된 지표, 단순 헬스 체크, 자가 치유 없음 |

## Kubernetes (K8s) 소개

컨테이너 앱의 **배포·확장·관리를 자동화**하는 오픈 소스 플랫폼. Google이 개발해 **CNCF**에 기부.

**필요성**: 마이크로서비스(수십~수백 개 서비스), 고가용성(24/7), 오토스케일링, 멀티 클라우드.

**해결하는 문제**: 서비스 디스커버리, 로드 밸런싱(정상 인스턴스로 자동 분산), **자가 치유**, **선언적 구성**(원하는 상태만 선언하면 자동 유지).

**핵심 개념**
- **선언적 관리**: YAML로 원하는 최종 상태 정의 → 현재 상태와 지속 비교 → 차이가 생기면 자동 복구
- **컨트롤러 패턴**: 지속 감시 → 차이 감지 → 조정 동작 수행

## Kubernetes 아키텍처 (마스터-워커)

### 컨트롤 플레인(마스터 노드) — 클러스터의 두뇌

| 구성 | 역할 |
| --- | --- |
| **API Server** (kube-apiserver) | 클러스터 프런트엔드, 모든 통신의 중심. RESTful API, 인증·인가, 요청 검증 |
| **etcd** | 분산 key-value 저장소. 모든 클러스터 상태 저장. **RAFT**로 일관성 보장. 백업·복구 지원 |
| **Scheduler** (kube-scheduler) | Pod를 **어느 노드에 배치할지** 결정. CPU·메모리·저장소 요구, Affinity/Anti-affinity, Taints/Tolerations 고려 |
| **Controller Manager** | 여러 컨트롤러 실행. 선언된 상태와 실제 상태의 일관성 유지, 장애 시 자동 복구 |

### 워커 노드 — 실제 컨테이너가 실행되는 서버

| 구성 | 역할 |
| --- | --- |
| **kubelet** | 노드 에이전트. Pod 생성·시작·모니터링·삭제, 컨테이너 런타임과 통신, 노드·Pod 상태를 API Server에 보고 |
| **kube-proxy** | 노드의 네트워크 규칙 유지. Service 객체를 실제 네트워크 연결로 변환, 적절한 Pod로 트래픽 전달(로드 밸런싱) |
| **Container Runtime** | 컨테이너 실제 실행. Docker, containerd, CRI-O 등 |

## 핵심 객체

### Pod
- 배포 가능한 **최소 단위**. 컨테이너 1개 이상 포함
- 같은 Pod의 컨테이너는 **네트워크와 저장소를 공유**
- **일시적(ephemeral)**: 생성·삭제되는 임시 객체. 각 Pod는 클러스터 내 고유 IP
- 패턴: 단일 컨테이너 Pod(가장 흔함), 멀티 컨테이너 Pod(긴밀한 결합, **사이드카** — 로그 수집·프록시·모니터링)

### Service
Pod 접근을 추상화한다. 필요한 이유: Pod가 재시작하면 **IP가 바뀜**, Pod 수가 동적으로 변함, 여러 Pod에 트래픽 분산 필요.

| 타입 | 설명 |
| --- | --- |
| **ClusterIP** (기본) | 클러스터 내부에서만 접근 가능한 가상 IP. 내부 서비스 통신 |
| **NodePort** | 각 노드의 특정 포트로 외부 접근. 주로 개발·테스트 |
| **LoadBalancer** | 클라우드 제공자의 로드 밸런서 연동. 운영 환경의 외부 트래픽 |

### Deployment
Pod와 ReplicaSet의 **선언적 업데이트**를 제공한다.
- 기능: 복제본 수 유지, **롤링 업데이트**(무중단), **롤백**, 스케일링
- 관계: Deployment → **ReplicaSet** 생성·관리 → 실제 **Pod** 생성·관리. 사용자는 ReplicaSet을 직접 다루지 않고 Deployment로 관리

## Minikube와 kubectl

- **Minikube**: 로컬에서 쿠버네티스를 돌리는 도구. **단일 노드** 클러스터, 학습·개발 최적화, 드라이버(Docker·VirtualBox·KVM)·애드온(대시보드·Ingress·스토리지) 지원. 운영 클러스터는 다중 노드·고가용성·확장성
- **kubectl**: 클러스터와 상호작용하는 CLI

```
kubectl [command] [TYPE] [NAME] [flags]
        get/create/apply/delete   pod/service/deployment   이름   -o, --namespace 등
```

```bash
minikube start --driver=docker
kubectl get nodes
kubectl apply -f my-pod.yaml
kubectl get pods
kubectl describe pod web-pod
kubectl logs web-pod
kubectl delete pod web-pod
kubectl run test-pod --image=nginx:1.21
kubectl scale deploy/nginx-deployment --replicas=2
```

## Kubernetes vs Docker Compose

| | Docker Compose | Kubernetes |
| --- | --- | --- |
| 적합한 상황 | 개발 환경, 소규모 앱, 프로토타이핑, CI/CD 테스트 환경 | 운영 환경, 마이크로서비스, 고가용성(24/7), 멀티 클라우드 |
| 복잡도·학습 곡선 | 쉽게 시작, Docker 개념의 확장 | 복잡한 구조, 새 개념 학습 필요 |
| 확장성·가용성 | 단일 호스트, 기본 재시작 정책 | 다중 호스트, 오토스케일링, 자가 치유 |

## 복습 질문 (교안) — 예시 답안

1. **Compose의 한계와 Kubernetes의 해결.** 단일 호스트·고가용성 부재·수동 복구·고급 배포 전략 부재를, 쿠버네티스가 다중 노드 클러스터·자가 치유·롤링 업데이트·오토스케일링으로 해결한다.
2. **Pod·Service·Deployment의 관계.** Pod는 컨테이너를 실행하는 최소 단위, Service는 IP가 바뀌는 Pod에 안정적 접근과 로드 밸런싱을 제공, Deployment는 Pod 복제본 수·업데이트·롤백을 관리한다.
3. **Minikube·kubectl 워크플로.** `minikube start` → `kubectl get nodes`로 확인 → YAML 작성 → `kubectl apply -f` → `get/describe/logs`로 상태 확인 → 필요 시 `scale`·`delete`.

> **8주차는 중간고사**다. 범위는 1~7주차이며, 6~7주차의 컨테이너·쿠버네티스가 핵심이다.
