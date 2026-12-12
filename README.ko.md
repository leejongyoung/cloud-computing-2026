# 클라우드 컴퓨팅, 2026 2학기

[English](README.md) · **한국어**

인하대학교 클라우드 컴퓨팅 수업의 소스 코드, 실습 스크립트, 학습 노트 저장소다. 이론과 주차별 실습(Ubuntu 리눅스)을 병행하며 서비스 모델·가상화에서 컨테이너·Kubernetes·서버리스·모니터링까지 다룬다. 실습 파일은 강의 저장소 [inhadeepblue/cloud_computing_2025](https://github.com/inhadeepblue/cloud_computing_2025)를 따르고, 2026년 기준으로 동작하도록 명령을 갱신했다.

## 바로가기

| 하고 싶은 것 | 이동 |
| --- | --- |
| 시험 대비 | [시험 대비 요약](docs/exam-review.md), [슬라이드(PPTX)](apple-silicon/cloud-computing-exam-review.pptx) |
| 교안 요약 읽기 | [docs/ 목차](docs/README.md) – 전 주차 한글 노트 |
| 영문 주차별 개요 | [docs/weekly-overview.en.md](docs/weekly-overview.en.md) |
| Apple Silicon에서 실습 | [apple-silicon/README.md](apple-silicon/README.md) |
| 실습 명령 찾기 | [실습 명령어(PPTX)](apple-silicon/cloud-computing-lab-commands.pptx) |

## 주차별 목차

| 주차 | 주제 | 학습 노트 | 실습 기록(Apple Silicon) | 원본 파일 |
| --- | --- | --- | --- | --- |
| 1 | 클라우드 개요, 5대 특성, 서비스·배치 모델 | [week01](docs/week01.md) | [week01](apple-silicon/week01.md) | – |
| 2 | 서비스 모델(IaaS·PaaS·SaaS·FaaS·CaaS), Flask·Heroku | [week02](docs/week02.md) | [week02](apple-silicon/week02.md) | [`apple-silicon/week02/`](apple-silicon/week02/) |
| 3 | 배치 모델, OpenSSH, Git | [week03](docs/week03.md) | [week03](apple-silicon/week03.md) | [`week03/`](week03/) |
| 4 | 데이터센터·클라우드 아키텍처, Vagrant Apache | [week04](docs/week04.md) | [week04](apple-silicon/week04.md) | [`week04/`](week04/) |
| 5 | 가상화, Vagrant 인라인 provisioning | [week05](docs/week05.md) | [week05](apple-silicon/week05.md) | [`week05/`](week05/) |
| 6 | 컨테이너와 Docker | [week06](docs/week06.md) | [week06](apple-silicon/week06.md) | [`week06/`](week06/) |
| 7 | Docker Compose와 Kubernetes | [week07](docs/week07.md) | [week07](apple-silicon/week07.md) | [`week07/`](week07/) |
| 8 | **중간고사** (1~7주차) | [week08](docs/week08.md) | [week08](apple-silicon/week08.md) | – |
| 9 | 클라우드 스토리지, MinIO | [week09](docs/week09.md) | [week09](apple-silicon/week09.md) | [`week09/`](week09/) |
| 10 | 네트워킹·보안 (VPC·IAM·TLS·DDoS) | [week10](docs/week10.md) | [week10](apple-silicon/week10.md) | [`week10/`](week10/) |
| 11 | 서버리스와 FaaS, OpenFaaS | [week11](docs/week11.md) | [week11](apple-silicon/week11.md) | [`week11/`](week11/) |
| 12 | 분산 시스템과 마이크로서비스 | [week12](docs/week12.md) | [week12](apple-silicon/week12.md) | [`week12/`](week12/) |
| 13 | 종합 복습·최종 프로젝트 (별도 교안 없음) | [week13](docs/week13.md) | [week13](apple-silicon/week13.md) | – |
| 14 | Flask 배포와 관측 (Prometheus·Grafana) | [week14](docs/week14.md) | [week14](apple-silicon/week14.md) | [`week14/`](week14/) |

8주차는 중간고사다. 13주차는 별도 교안이 없고, 14주차는 강의 저장소의 실습 가이드가 출처다.

## 주차별 설명 영상

[9주차](videos/week09.mp4) · [10주차](videos/week10.mp4) · [11주차](videos/week11.mp4) · [12주차](videos/week12.mp4) · [13주차](videos/week13.mp4) · [14주차](videos/week14.mp4)

[영상 목록](videos/README.md)에 주제, 재생 시간, 한국어 SRT 자막을 정리했다.

## x86과 Apple Silicon

| | x86 (amd64) | Apple Silicon (arm64) |
| --- | --- | --- |
| Vagrant 실습(4~5주차) | `Vagrantfile` | `Vagrantfile.arm64` – [week04](week04/README.md), [week05](week05/README.md) 참고 |
| Docker·Kubernetes·OpenFaaS 실습 | 각 주차 가이드의 명령(아키텍처 자동 선택) | [apple-silicon/](apple-silicon/README.md) – OrbStack + Ubuntu 26.04 LTS |

## 2026년 기준 명령 변경

| 영역 | 변경 |
| --- | --- |
| MinIO(9주차) | `quay.io/minio/minio`는 HTTP 401, `dl.min.io`는 410을 반환해 공식 GitHub 릴리스 바이너리로 이미지를 직접 빌드한다([`week09/minio.Dockerfile`](week09/minio.Dockerfile)) |
| kubectl·minikube(7주차) | CPU 아키텍처에 맞는 바이너리 선택(`dpkg --print-architecture`) |
| 이미지 | postgres 17-alpine, mysql 8.4(arm64 지원), python 3.13/3.14, OpenFaaS `node22` 템플릿 |
| Compose | `docker compose`(v2), 사용하지 않는 `version:` 키 제거 |
| Vagrant | 포트 포워딩을 `127.0.0.1`로 제한 |

## 저장소 구성

```text
README.md / README.ko.md   개요 (영어 / 한국어)
docs/                      학습 노트, 시험 대비 요약, 영문 개요
apple-silicon/             Apple Silicon(OrbStack + Ubuntu 26.04) 실습 기록·스크립트
videos/                    9~14주차 한국어 설명 영상과 자막
week03/ ... week14/        원본 실습 파일과 가이드
```

## 사용 도구

Git, Heroku CLI, OpenSSH, Vagrant(VirtualBox / Parallels), Docker, Docker Compose, Minikube, kubectl, Helm, OpenFaaS(`faas-cli`, `arkade`), MinIO, Prometheus, Grafana, Python(Flask), 셸 스크립트.
