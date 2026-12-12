# 클라우드 컴퓨팅 시험 대비 요약

[목차](README.md) · [1주차](week01.md) · [14주차](week14.md)

I-Class 교안(1~7, 9~12주차)과 강의 저장소 실습(14주차)을 한 번에 훑는 요약이다. 주차별 상세는 [docs/week01.md](week01.md) ~ [week14.md](week14.md). 교안의 수치(점유율·가격·성능 비교)는 교안이 제시한 값이다. 8주차는 중간고사, 13주차는 별도 교안이 없다.

## 1. 클라우드 기본 (1~3주차)

**5대 특성**: 온디맨드 셀프서비스 · 광범위한 네트워크 접근 · 자원 풀링(멀티테넌트) · 빠른 탄력성 · 측정 가능한 서비스

| 용어 | 뜻 |
| --- | --- |
| 확장성 | 늘어난 부하를 **수용**하는 능력 |
| 탄력성 | 부하에 맞춰 자원을 **늘리고 줄이는** 성질 |
| 온디맨드 프로비저닝 | 필요할 때 즉시 자원을 할당 |

**서비스 모델** (관리 범위: IaaS > CaaS > PaaS > FaaS > SaaS 순으로 줄어듦)

| 모델 | 제공받는 것 | 사용자가 관리 | 예 |
| --- | --- | --- | --- |
| IaaS | 가상 서버·저장소·네트워크 | OS, 미들웨어, 앱 | EC2, Azure VM |
| CaaS | 컨테이너 관리·오케스트레이션 | 컨테이너 이미지, 설정 | ECS, GKE, AKS |
| PaaS | 개발·배포 플랫폼 | 앱 코드, 설정 | Heroku, App Engine |
| FaaS | 이벤트로 실행되는 함수(서버리스) | 함수 코드 | Lambda, Azure Functions |
| SaaS | 완성된 앱 | 없음(사용만) | Gmail, Salesforce |

**배치 모델**

| 모델 | 특징 | 키워드 |
| --- | --- | --- |
| Public | 제공자의 공유 인프라 | 저비용·빠른 확장 / 통제 낮음, 데이터 주권, 벤더 종속 |
| Private | 한 조직 전용 | 최고 보안·통제 / 높은 비용, 확장 제한 |
| Hybrid | 공용+전용 연결 | 버스팅, 데이터 계층화, 워크로드 분리, 재해 복구 / 관리·통합 복잡 |
| Community | 유사 요구 조직이 공동 사용 | 비용 분담, 업종 규정 / 거버넌스 복잡 |

선택 기준: 예산, 보안, 규정 준수, 확장성, 통제. 하이브리드 솔루션: AWS Outposts, Azure Arc, Google Anthos.

## 2. 데이터센터와 가상화 (4~5주차)

**데이터센터**: 랙(19인치, 42U/48U, 1U=1.75인치) · 전력(UPS → PDU → 발전기, **A/B 이중 전원**) · 냉각(전체 전력의 **30~50%**, CRAC/CRAH, 핫/콜드 아일, 액체 냉각 RDHx·DLC) · 네트워크(**Core → Distribution → Access(ToR)**)

| 저장 방식 | 접근 단위 | 특징 |
| --- | --- | --- |
| DAS | 서버에 직접 연결 | 단순·저렴·빠름 / 공유 불가 |
| NAS | **파일** (NFS, SMB) | 다중 사용자, 협업 |
| SAN | **블록** (Fibre Channel, iSCSI) | 고성능·저지연, 비싸고 복잡 |

**Tier**: I 99.671%(단일 경로) · II 99.741%(부분 이중화) · III 99.982%(N+1, 운영 중 유지보수) · IV 99.995%(2N, 장애 허용)

**클라우드 아키텍처**: 프런트엔드(UI + API 게이트웨이·CDN·로드 밸런서) / 백엔드(Application·Service·Runtime·Storage·Infrastructure·Management·Security)

**가상화**

| 하이퍼바이저 | 설명 | 예 |
| --- | --- | --- |
| Type 1 (Bare-metal) | 하드웨어 위에서 직접 동작 | ESXi, Hyper-V, KVM(교안 기준) |
| Type 2 (Hosted) | 호스트 OS 위에서 동작 | VirtualBox |

| 영역 | 소프트웨어 방식 | 하드웨어 지원 |
| --- | --- | --- |
| CPU | 바이너리 변환(호환성↑, 오버헤드↑) | **Intel VT-x / AMD-V** (BIOS에서 활성화 필요) |
| 메모리 | **섀도 페이지 테이블**(변경마다 VM Exit) | **EPT / NPT**(하드웨어가 변환, 최대 48% 향상) |

- 네트워크: **VLAN**(논리 분할) · **SDN**(제어·데이터 평면 분리) · **NFV**(네트워크 기능의 소프트웨어화: VNF·NFVI·MANO). SDN과 NFV는 상호 보완
- 저장소: 여러 장치를 하나의 논리 풀로(통합 관리, 동적 할당, 자동 페일오버)
- 장점: 활용률 15~20% → 70~80%, 비용 절감, 빠른 프로비저닝 / 단점: 오버헤드, 복잡성, **VM 스프롤**

**Vagrant**: `vagrant up`(생성+provisioning) · `ssh` · `halt` · `destroy`. 4주차 Apache 자동 설치(80→8080), 5주차 인라인 provisioning(SSH 22→2221)

## 3. 컨테이너와 Docker (6주차)

| | VM | 컨테이너 |
| --- | --- | --- |
| 구조 | 하이퍼바이저 + VM마다 게스트 OS | 호스트 **커널 공유** |
| 격리 | OS 수준 | 프로세스 수준 |
| 시작 | 수 분 | 1~2초 |
| 자원 활용률(교안) | 42% | 78% |

**Docker 구조**: Client(CLI) →(REST API)→ Daemon(dockerd) → containerd(고수준) + runc(저수준)

| 개념 | 설명 |
| --- | --- |
| 이미지 | **읽기 전용** 계층 템플릿. Dockerfile 명령 하나 = 계층 하나. 불변·증분·공유 |
| 컨테이너 | 이미지의 실행 인스턴스. 실행 시 **Copy-on-Write** 읽기/쓰기 계층 추가 |
| 레지스트리 | Docker Hub(공개), ECR·GCR·ACR·Harbor(비공개). 스캔·RBAC·Content Trust |
| 최적화 | 멀티 스테이지 빌드, 레이어 캐싱(자주 안 바뀌는 것 먼저), Alpine |

**네트워크**: bridge(기본, NAT, **이름으로 DNS**) · host(격리 없음, 최고 성능) · none(완전 격리) · overlay(다중 호스트, VXLAN)
**데이터**: Volume(권장) · Bind mount(호스트 경로, 개발용) · tmpfs(메모리)

```bash
docker run -d -p 8080:80 --name web nginx:alpine   # 호스트 8080 → 컨테이너 80
docker ps / images / logs web / exec -it web /bin/sh
docker stop|start|rm web, docker rmi <image>, docker build -t name:tag .
docker volume create v && docker run -v v:/lab alpine ...
```

## 4. Compose와 Kubernetes (7주차)

**Compose**: `docker-compose.yml`(`services`·`volumes`·`networks`; `image` `build` `ports` `environment` `depends_on`). **한계**: 단일 호스트, 고가용성 없음, 수동 복구, 롤링·카나리 없음, 자가 치유 없음.

```bash
docker compose up -d / ps / logs web / exec db psql -U admin -d myapp
docker compose up -d --scale redis=2 / down -v
```

| 위치 | 구성요소 | 역할 |
| --- | --- | --- |
| Control Plane | API Server | 모든 통신의 중심. REST, 인증·인가 |
| | etcd | 클러스터 상태 key-value 저장, RAFT |
| | Scheduler | Pod를 **어느 노드에 둘지** 결정 |
| | Controller Manager | 선언된 상태와 실제 상태 일치 유지 |
| Worker Node | kubelet | 노드 에이전트, Pod 관리·상태 보고 |
| | kube-proxy | Service 네트워크 규칙, 로드 밸런싱 |
| | Container Runtime | containerd, CRI-O, Docker |

**선언적 관리**: 원하는 상태 정의 → 현재 상태 감시 → 차이를 자동 조정(컨트롤러 패턴)

| 객체 | 역할 |
| --- | --- |
| **Pod** | 최소 배포 단위. 컨테이너 1개 이상, 네트워크·저장소 공유, 일시적(IP 바뀜). 사이드카 패턴 |
| **Service** | Pod 앞의 안정적 접근점. **ClusterIP**(내부, 기본) · **NodePort**(노드 포트, 개발용) · **LoadBalancer**(클라우드 LB) |
| **Deployment** | 복제본 수 유지, 롤링 업데이트, 롤백, 스케일링. Deployment → ReplicaSet → Pod |

```bash
minikube start --driver=docker    # 단일 노드 클러스터
kubectl [command] [TYPE] [NAME] [flags]
kubectl apply -f my-pod.yaml / get pods / describe pod web-pod / logs web-pod
kubectl scale deploy/nginx-deployment --replicas=2
```

Compose = 개발·소규모·프로토타입·CI. Kubernetes = 운영·마이크로서비스·고가용성·멀티 클라우드.

## 5. 스토리지와 보안 (9~10주차)

| | 파일 | 블록 | 객체 |
| --- | --- | --- | --- |
| 구조 | 폴더·파일 계층 | 고정 크기 블록(LBA) | 데이터+메타데이터+ID, 평면 |
| 접근 | NFS, SMB | 직접 블록 | REST API |
| 강점 | 공유·협업 | 저지연·높은 IOPS | 무제한 확장·저비용·내구성 |
| 약점 | 확장·동시 접근 | 비용·복잡 | 지연, 수정은 객체 교체, **최종 일관성** |
| 용도 | 문서 공유 | DB, VM 디스크 | 백업, 미디어, 빅데이터 |
| AWS / Azure / GCP | EFS / Files / Filestore | EBS / Disks / Persistent Disk | S3 / Blob / Cloud Storage |

**백업**: **3-2-1**(복사본 3, 매체 2종, 원격 1) · 전체 / 증분(마지막 백업 이후) / **차등**(마지막 **전체** 이후) · **RTO**(복구 시간 목표) / **RPO**(복구 시점 목표) · 복구 테스트
**암호화**: AES-256(대칭, 대용량) · RSA(비대칭, 키 교환·서명) · 저장 중(서버 측/클라이언트 측) · 전송 중(TLS, VPN)
**수명 주기**: Hot → Cold → Archive, 자동 이동·삭제

**VPC**: CIDR · 서브넷 · 라우트 테이블 · 인터넷 게이트웨이 · NAT 게이트웨이(프라이빗 서브넷의 아웃바운드). 퍼블릭 서브넷(웹·API) / 프라이빗 서브넷(DB·앱). 3-tier: Web → App → DB

| | 보안 그룹 | 네트워크 ACL |
| --- | --- | --- |
| 수준 | **인스턴스** | **서브넷** |
| 상태 | **Stateful** | **Stateless** |
| 규칙 | 허용만(기본 거부) | 허용 + 거부 |
| 처리 | 모든 규칙 평가 | **순서대로** |

**IAM**: 인증(누구인가) ≠ 인가(무엇을 할 수 있나). User · Group · Role(임시 자격 증명, STS) · Policy(JSON). **최소 권한**, MFA, RBAC
**TLS 핸드셰이크**: Client Hello → Server Hello+인증서+키 교환 → Client 키 교환+Change Cipher Spec → 암호화 통신. 세션 키는 세션마다 새로 생성
**DDoS**: 볼륨(DNS 증폭 → 필터링·대역폭) · 프로토콜(SYN Flood → 상태 추적·방화벽) · **L7**(HTTP 폭주 → WAF·요청 제한). Anycast/CDN, 오토스케일링
**심층 방어**(VPC → SG → IAM → 암호화, 겹겹이) · **제로 트러스트**(아무것도 신뢰하지 않고 모두 검증)

**MinIO(S3 호환) 실습**

```bash
mc mb cloud/storage-lab && mc version enable cloud/storage-lab
mc mirror ./test_files cloud/storage-lab/source          # 업로드
mc mirror cloud/storage-lab/source ./restored            # 복원
diff -qr test_files restored                             # 바이트 일치 확인
mc ls --versions cloud/storage-lab/<key>                 # 같은 키의 여러 버전
```

boto3 Put·Head·Get, **서명 URL**(제한 시간 접근). Docker 네트워크: 같은 bridge는 **이름으로 통신**, `--internal`·다른 bridge는 IP로도 접근 불가, `-p` 없는 DB는 포트 미게시.

## 6. 서버리스와 분산 시스템 (11~12주차)

**서버리스/FaaS**: 인프라 관리 없음 · 이벤트 기반 · 자동 확장 · **사용량 과금**. 한계: **콜드 스타트**(100ms~수 초), 실행 15분·메모리 10GB 제한(Lambda), **무상태**, 벤더 종속
- 구성: Function · Event Source · Event Router · Runtime · State Store(외부)
- 동기(API Gateway→함수→응답) vs 비동기(이벤트→큐→함수)
- **EDA**: 느슨한 결합. 생성 → 라우팅 → 처리 → 상태 갱신. **Fan-Out**(1→N 병렬) · **Fan-In**(N→1 집계) · Event Sourcing · CQRS
- 콜드 스타트: Go 50ms < Python < Node.js < C# < Java(500~1000ms). 줄이기: 패키지 축소, 언어 선택, 워밍, 레이어
- 설계: **단일 책임 · 무상태 · 멱등성**, 지수 백오프 재시도, **DLQ**, 환경 변수로 비밀 관리, 최소 IAM

**분산 시스템**: 도전 과제 = 네트워크 분할 · **부분 장애** · 동시성 · 일관성

| | 내용 |
| --- | --- |
| **CAP** | 분할(P) 상황에서 **C(일관성)와 A(가용성) 중 택1** |
| CP | 일관성 우선, 일부 요청 거부. 은행·재고 (HBase, MongoDB 일부) |
| AP | 가용성 우선, 오래된 데이터 가능. SNS·DNS (Cassandra, DynamoDB) |
| ACID / BASE | 전부 아니면 전무·일관·격리·영속 / Basically Available·Soft state·Eventually consistent |

| 패턴 | 설명 |
| --- | --- |
| 동기 / 비동기 | REST·gRPC·GraphQL, 블로킹, 강한 결합 / Kafka·RabbitMQ·SQS, 느슨한 결합 |
| Pub-Sub / Queue | 여러 구독자가 같은 이벤트 / 하나의 소비자가 메시지 처리 |
| 서비스 디스커버리 | 클라이언트 측(Eureka, Consul) vs 서버 측(**K8s Service**, ELB) |
| API 게이트웨이 | **외부 경계**(north-south), 중앙 집중. Kong |
| 서비스 메시 | **내부 통신**(east-west), 사이드카. Istio, Linkerd. mTLS |
| **SAGA** | 로컬 트랜잭션 + **보상 트랜잭션**. 코레오그래피(이벤트 자율) vs 오케스트레이션(중앙 조정자) |
| **CQRS** | 쓰기(Command)·읽기(Query) 모델 분리, 독립 확장, 최종 일관성 |
| 이벤트 소싱 | 모든 변경을 이벤트로 저장·재생, 감사 추적 |
| **서킷 브레이커** | Closed → (실패 임계) → Open → (타임아웃) → Half-Open → 성공 시 Closed / 실패 시 Open |
| Retry·Timeout·Bulkhead·Fallback | 지수 백오프 재시도 · 시간 제한 · 자원 격리 · 대체 응답 |
| 관측성 3축 | **Logs · Metrics · Traces**. Trace / Span / Context Propagation. OpenTelemetry, Jaeger |

K8s 운영: 자원 limit · **liveness**(재시작) / **readiness**(트래픽 수신) / startup probe · ConfigMap·Secret · Namespace. Service 타입 + **Ingress**(HTTP 라우팅, TLS 종료).

**모놀리식 vs 마이크로서비스**: 단일 코드·전체 배포·전체 확장·장애가 전체 영향 / 독립 서비스·독립 배포·선택 확장·장애 격리(대신 운영·일관성 복잡)

**OpenFaaS 실습**

```bash
arkade install openfaas-ce
faas-cli template store pull node22 && faas-cli new hello --lang node22
faas-cli build -f hello.yml && docker push localhost:5500/cloud/hello:v1
faas-cli deploy -f calculator.deploy.yml
helm upgrade --install openfaas openfaas/openfaas --namespace openfaas
```

호출 `http://<gateway>/function/<이름>`. 텍스트 본문은 `Content-Type: text/plain` 명시. `ImagePullBackOff` → 레지스트리 주소·HTTP 설정 확인(CE는 이미지를 항상 pull). 계산기: 덧셈 12, 곱셈 42, 나눗셈 6, 0으로 나누기 **HTTP 400**.

## 7. 통합 실습 (14주차)

Flask(`/health` `/api/hello` `/metrics` `/error`) + PostgreSQL + Redis + **Prometheus**(`/metrics` scrape) + **Grafana**(시각화). Kubernetes에서 Flask 3개 복제본, NodePort 30500, readiness `/ready` · liveness `/health`. **배포 성공 ≠ 앱 응답 ≠ 지표 수집**, 각각 따로 확인.

## 8. 자주 헷갈리는 비교

| 비교 | 정리 |
| --- | --- |
| 확장성 vs 탄력성 | 부하 수용 vs 부하에 따라 늘리고 **줄임** |
| PaaS vs CaaS | 앱 코드·설정 vs 컨테이너 이미지·배포 구성 |
| FaaS vs PaaS | 이벤트당 함수 실행·실행 시간 과금 vs 앱 단위 플랫폼 |
| 이중화 vs 백업 | 서비스 지속(가용성) vs 데이터 복구 |
| 증분 vs 차등 | 마지막 **백업** 이후 vs 마지막 **전체 백업** 이후 |
| NAS vs SAN | 파일 단위·NFS/SMB vs 블록 단위·전용 네트워크 |
| Type 1 vs Type 2 | 하드웨어 직접 vs 호스트 OS 위 |
| SPT vs EPT | 소프트웨어 테이블, VM Exit 잦음 vs 하드웨어 이중 테이블 |
| SDN vs NFV | 제어·데이터 평면 분리 vs 네트워크 장비 기능의 소프트웨어화 |
| VM vs 컨테이너 | 게스트 OS 포함 vs 커널 공유 |
| 이미지 vs 컨테이너 | 읽기 전용 템플릿 vs 실행 인스턴스 |
| Volume vs Bind mount | Docker 관리 vs 호스트 경로 직접 |
| `-p 8080:80` | **호스트** 8080 → **컨테이너** 80 |
| Compose vs Kubernetes | 단일 호스트·개발용 vs 클러스터·자가 치유·운영용 |
| ClusterIP / NodePort / LB | 내부 전용 / 노드 포트 / 클라우드 LB |
| 보안 그룹 vs ACL | 인스턴스·stateful·허용만 vs 서브넷·stateless·허용+거부 |
| 인증 vs 인가 | 누구인가 vs 무엇을 할 수 있나 |
| 대칭 vs 비대칭 | 같은 키·대용량 vs 키 쌍·키 교환·서명 |
| API 게이트웨이 vs 서비스 메시 | 외부 north-south vs 내부 east-west |
| 코레오그래피 vs 오케스트레이션 | 중앙 조정자 없음 vs 있음 |
| SAGA vs 서킷 브레이커 | 실패 후 **보상** vs 반복 실패 시 **차단** |
| CP vs AP | 일관성 우선·요청 거부 vs 가용성 우선·오래된 데이터 |
| readiness vs liveness | 트래픽 수신 가능 vs 생존(재시작) |

## 9. 스스로 점검

1. 서비스 모델 5개를 사용자 관리 범위가 큰 순서로. → IaaS, CaaS, PaaS, FaaS, SaaS
2. 하이브리드의 통합 패턴 4가지는? → 클라우드 버스팅, 데이터 계층화, 워크로드 분리, 재해 복구
3. 컨테이너를 지워도 데이터가 남게 하려면? → **볼륨**
4. Pod IP가 바뀌어도 접속이 유지되는 이유? → **Service**가 안정적 접근점 제공
5. Compose의 한계 세 가지? → 단일 호스트, 고가용성·자가 치유 부재, 고급 배포 전략 부재
6. 3-2-1 규칙은? → 복사본 3개, 매체 2종, 원격 1개
7. 보안 그룹이 stateful이라는 뜻은? → 인바운드 규칙에 맞는 응답(아웃바운드)을 자동 허용
8. 서버리스에서 같은 이벤트가 두 번 와도 안전하려면? → **멱등성**
9. 네트워크 분할 시 은행 시스템이 택하는 쪽은? → **CP**(일관성 우선, 일부 요청 거부)
10. 서킷 브레이커의 세 상태와 전이는? → Closed → Open → Half-Open → (성공) Closed / (실패) Open
11. 컨테이너가 떴다고 서비스가 정상이라 할 수 없는 이유? → 앱 응답, 데이터 연결, 지표 수집은 각각 다른 검증
