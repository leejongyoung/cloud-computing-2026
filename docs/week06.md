# 6주차 · 컨테이너와 Docker

[목차](README.md) · [← 5주차](week05.md) · [7주차 →](week07.md) · [시험 대비 요약](exam-review.md)

> 교안: `week06.pdf` · 실습 기록: [apple-silicon/week06.md](../apple-silicon/week06.md)

## 컨테이너 개요

앱과 실행에 필요한 모든 의존성을 **격리된 환경**에 패키징하는 기술. OS 수준 가상화로 **호스트 OS 커널을 공유**하면서 앱을 격리한다. "내 컴퓨터에서는 되는데"를 해결하려고 등장했다.

**동기**: 환경 일관성(개발·테스트·운영 차이 제거), 의존성 관리(앱별 라이브러리 독립), 배포 효율, 자원 효율(VM보다 활용률 높음).

### 컨테이너 vs VM

| | VM | 컨테이너 |
| --- | --- | --- |
| 구조 | 물리 서버 → 하이퍼바이저 → **VM마다 완전한 게스트 OS** → 앱 | 물리 서버 → 호스트 OS → 컨테이너 런타임 → 앱 |
| 자원 활용률(교안 인용 연구) | 42% | **78%** |
| 성능(교안 인용 연구) | 상대적으로 낮음 | 처리량 28% 높음, 지연 37% 낮음 |
| 시작 시간 | 수 분 | **1~2초** |

## Docker 구조

클라이언트-서버 구조.

| 구성 | 역할 |
| --- | --- |
| **Docker Client (CLI)** | 사용자 인터페이스. REST API로 데몬과 통신 |
| **Docker Daemon (dockerd)** | 이미지·컨테이너·네트워크·볼륨 관리. API 요청 처리. 백그라운드 시스템 서비스 |
| **containerd** | 고수준 런타임. 이미지 관리와 컨테이너 수명 주기 |
| **runc** | 저수준 런타임. 실제 컨테이너 실행 |

### Docker 객체

- **이미지**: 컨테이너를 만드는 **읽기 전용 템플릿**. 앱 코드·런타임·라이브러리·환경 변수 포함. 계층 구조로 저장·전송 효율적
- **컨테이너**: 이미지의 실행 가능한 인스턴스. 자체 파일시스템·네트워크를 가진 격리된 프로세스
- **레지스트리**: 이미지 저장·배포 서비스(Docker Hub, AWS ECR 등)

## 이미지 계층 시스템

Dockerfile의 **명령 하나가 계층 하나**가 된다.

```dockerfile
FROM alpine:latest                        # 베이스 계층
RUN apk update && apk add nodejs          # 계층 1: 패키지 설치
RUN echo "Hello" > app.js                 # 계층 2: 파일 생성
```

- **불변성**: 만들어진 계층은 읽기 전용
- **증분 변경**: 각 계층은 이전 계층과의 차이만 포함
- **공유 가능**: 여러 이미지가 동일 계층을 공유
- **유니온 파일시스템**: 여러 계층을 하나의 논리 파일시스템으로 결합. 기본 스토리지 드라이버는 **overlay2**, 컨테이너 실행 시 **Copy-on-Write**로 읽기/쓰기 계층을 추가

**이미지 최적화**
- **멀티 스테이지 빌드**: 빌드 단계와 실행 단계를 분리해 최종 이미지 축소
- **레이어 캐싱**: 자주 바뀌지 않는 의존성을 먼저 복사해 빌드 시간 단축
- **가벼운 베이스 이미지**: Alpine Linux로 보안·성능 향상

## Docker 네트워킹

| 모드 | 특징 | 장·단점 / 용도 |
| --- | --- | --- |
| **Bridge (기본)** | 격리된 사설 내부 네트워크, 외부 통신은 **NAT**, 같은 네트워크에서는 **이름으로 DNS 해석** | 일반적인 컨테이너 통신 |
| **Host** | 컨테이너가 호스트의 네트워크 스택을 직접 사용 | 성능 최고·포트 직접 바인딩 / 격리 없음(보안 위험), 포트 충돌 |
| **None** | 네트워크 연결 없음 | 완전 격리. 보안이 중요한 배치 작업 |
| **Overlay** | 여러 Docker 호스트에 걸친 통신. **VXLAN** 터널, etcd·Consul로 네트워크 정보 관리, 암호화 | 다중 호스트 |

## 볼륨과 데이터 관리

컨테이너는 본래 **일시적(ephemeral)**이므로 데이터 영속성에 볼륨이 필수다.

| 방식 | 특징 |
| --- | --- |
| **Volume (권장)** | Docker가 관리(`/var/lib/docker/volumes/`), 호스트와 분리, Docker CLI로 백업 쉬움 |
| **Bind Mount** | 호스트 디렉터리 직접 마운트. 개발 중 소스 공유에 유용 / 호스트 파일시스템 노출 위험 |
| **tmpfs** | 메모리 기반. 임시 데이터·캐시 |

사용 시나리오: DB 데이터 영속화(PostgreSQL, MySQL), 여러 컨테이너의 로그 수집, 공통 설정 파일 공유.

## 컨테이너 레지스트리

- **Public**: Docker Hub. 수백만 이미지, 공식(Official) 인증 이미지, GitHub/Bitbucket 자동 빌드 연동
- **Private**: AWS ECR, Google Container Registry(GCR), Azure Container Registry(ACR), Harbor(오픈 소스)
- **보안**: 이미지 취약점 스캔, 접근 제어(**RBAC**), 이미지 서명(**Docker Content Trust**)

## 기본 명령

```bash
docker run hello-world
docker pull nginx:alpine
docker run -d -p 8080:80 --name web nginx:alpine   # 호스트 8080 → 컨테이너 80
docker ps          docker images         docker logs web
docker exec -it web /bin/sh
docker stop web    docker start web      docker rm web      docker rmi <image>
docker build -t name:tag .
docker volume create v
docker system prune -a
```

## 실습: 구구단 앱과 볼륨

C++ 구구단 코드를 Alpine 다단계 이미지로 빌드해 `7 x 9 = 63`을 확인하고, 첫 컨테이너를 지운 뒤에도 **같은 볼륨**의 데이터를 두 번째 컨테이너가 읽는 것을 확인한다. 상세: [apple-silicon/week06.md](../apple-silicon/week06.md)

## 복습 질문 (교안) — 예시 답안

1. **컨테이너 vs VM.** 아키텍처: VM은 VM마다 게스트 OS가 있고 컨테이너는 호스트 커널을 공유. 성능: 컨테이너가 시작이 빠르고 자원 활용률이 높다. 격리: VM은 OS 수준으로 강하고 컨테이너는 프로세스 수준이다.
2. **이미지 계층이 효율적인 이유와 크기 최적화.** 계층은 불변·증분이라 여러 이미지가 공유해 저장·전송이 효율적이다. 멀티 스테이지 빌드, 캐시를 고려한 명령 순서, Alpine 같은 경량 베이스로 줄인다.
3. **Bridge·Host·Overlay.** Bridge는 NAT+DNS로 단일 호스트의 일반 통신, Host는 격리 없이 최고 성능, Overlay는 VXLAN으로 여러 호스트를 연결한다.
