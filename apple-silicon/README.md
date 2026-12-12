# Apple Silicon · Ubuntu 26.04 LTS 실습

Apple Silicon Mac의 OrbStack에서 Ubuntu 26.04.1 LTS ARM64로 실행한 기록이다. 강의 자료 기준은 [원본 커밋 f0b5457](https://github.com/leejongyoung/cloud_computing_2025/tree/f0b545753bfb6b034d1b710d455ce1024057869c)이다.

이론 정리와 시험 대비 요약은 [docs/exam-review.md](../docs/exam-review.md)와 [주차별 정리](../README.md#주차별-정리)에 있다.

시험 대비 슬라이드는 주차별 핵심 개념, 실행 결과, 연습 문제 8개와 해설을 담았다. [클라우드 컴퓨팅 시험 대비 PPTX](cloud-computing-exam-review.pptx)

실습 명령어 슬라이드는 Mac과 Ubuntu에서 실행할 명령을 복사 가능한 블록으로 묶고, 성공 기준과 오류 진단 명령을 함께 담았다. [클라우드 컴퓨팅 실습 명령어 PPTX](cloud-computing-lab-commands.pptx)

| 주차 | 실습과 확인 결과 |
| --- | --- |
| [01](week01.md) | 오리엔테이션과 공통 Ubuntu 환경 |
| [02](week02.md) | Flask·Gunicorn과 Heroku Procfile의 로컬 HTTP 200 |
| [03](week03.md) | OpenSSH 키 인증과 로컬 Git push |
| [04](week04.md) | Apache 프로비저닝과 강의 HTML 대조 |
| [05](week05.md) | 별도 Ubuntu 머신의 자원 제한과 재시작 |
| [06](week06.md) | ARM64 구구단 이미지와 Docker 볼륨 |
| [07](week07.md) | Compose 스케일링, Minikube Pod·Deployment·NodePort |
| [08](week08.md) | 중간고사 범위 복습 |
| [09](week09.md) | MinIO 객체·버전·백업·복원, S3 API |
| [10](week10.md) | Docker bridge의 DNS와 네트워크 격리 |
| [11](week11.md) | OpenFaaS CE 설치와 Node.js 인사 함수 |
| [12](week12.md) | Helm 재적용과 계산기 함수 검증 |
| [13](week13.md) | 별도 강의 자료가 없어 9~12주차 복습 |
| [14](week14.md) | Flask 3개 복제본, Prometheus, Grafana |

## 재현 순서

저장소를 받은 Apple Silicon Mac에서 OrbStack을 실행하고 이 디렉터리로 이동한다. `setup`은 격리 머신 `cloud-course-2604`를 만들고 Ubuntu에 패키지와 CLI를 설치한다. 원본 실습 파일은 고정한 커밋에서 Ubuntu의 `~/course`로 받는다.

```bash
cd apple-silicon
./recipe.sh setup
./recipe.sh 02
./recipe.sh 03
./recipe.sh 04
./recipe.sh 05
./recipe.sh 06
./recipe.sh 07-compose
./recipe.sh 07-kube
./recipe.sh 09
./recipe.sh 10
./recipe.sh faas-build
./recipe.sh 11
./recipe.sh 12
./recipe.sh 14-compose
./recipe.sh 14-kube
```

스크립트 수정 후에는 `./recipe.sh sync`로 Ubuntu의 `~/lab-kit`에 복사한다. Ubuntu 셸은 `orb -m cloud-course-2604 -u lab -w /home/lab`로 연다. 아래 주차별 문서에서 **Mac**과 **Ubuntu** 표기는 명령을 실행할 위치다. 실습 출력과 로컬 로그인 설정은 Ubuntu의 `~/lab-results/`에 생성된다.

| 구성 | 실제 확인한 버전 |
| --- | --- |
| 머신 | OrbStack 2.2.5, Ubuntu 26.04.1 LTS ARM64 |
| 컨테이너 | Docker Engine 29.10.1, Docker Compose 5.8.1 |
| Kubernetes | Minikube 1.39.0, Kubernetes 및 kubectl 1.37.3 |
| OpenFaaS 도구 | Arkade 0.12.1, Helm 3.22.1, faas-cli 0.18.18 |
| 14주차 모니터링 | Prometheus 3.16.0, Grafana 13.1.0 |

[Ubuntu 26.04 릴리스 노트](https://documentation.ubuntu.com/release-notes/26.04/) · [OrbStack Linux 머신 문서](https://docs.orbstack.dev/machines/) · [Docker Engine Ubuntu 설치 문서](https://docs.docker.com/engine/install/ubuntu/)
