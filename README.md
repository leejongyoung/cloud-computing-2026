# Cloud Computing, Fall 2026

**English** · [한국어](README.ko.md)

Source code, lab scripts, and study notes for a university Cloud Computing course (Inha University). The course alternates theory with weekly hands-on labs on Ubuntu Linux, from service models and virtualization to containers, Kubernetes, serverless, and monitoring. Lab files follow the course repository [inhadeepblue/cloud_computing_2025](https://github.com/inhadeepblue/cloud_computing_2025); commands are updated to work in 2026.

## Start here

| I want to... | Go to |
| --- | --- |
| Review for the exam | [Exam review](docs/exam-review.md) (Korean), [slides (PPTX)](apple-silicon/cloud-computing-exam-review.pptx) |
| Read the lecture summaries | [docs/ index](docs/README.md) – Korean notes for every week |
| Read the English weekly overview | [docs/weekly-overview.en.md](docs/weekly-overview.en.md) |
| Run the labs on Apple Silicon | [apple-silicon/README.md](apple-silicon/README.md) |
| Look up lab commands | [Lab commands (PPTX)](apple-silicon/cloud-computing-lab-commands.pptx) |

## Weekly index

| Week | Topic | Notes (KO) | Lab record (Apple Silicon) | Source files |
| --- | --- | --- | --- | --- |
| 1 | Course intro, cloud characteristics, service & deployment models | [week01](docs/week01.md) | [week01](apple-silicon/week01.md) | – |
| 2 | Service models (IaaS/PaaS/SaaS/FaaS/CaaS), Flask on PaaS | [week02](docs/week02.md) | [week02](apple-silicon/week02.md) | [`apple-silicon/week02/`](apple-silicon/week02/) |
| 3 | Deployment models, OpenSSH, Git | [week03](docs/week03.md) | [week03](apple-silicon/week03.md) | [`week03/`](week03/) |
| 4 | Data centers & cloud architecture, Vagrant Apache | [week04](docs/week04.md) | [week04](apple-silicon/week04.md) | [`week04/`](week04/) |
| 5 | Virtualization, Vagrant inline provisioning | [week05](docs/week05.md) | [week05](apple-silicon/week05.md) | [`week05/`](week05/) |
| 6 | Containers & Docker | [week06](docs/week06.md) | [week06](apple-silicon/week06.md) | [`week06/`](week06/) |
| 7 | Docker Compose & Kubernetes | [week07](docs/week07.md) | [week07](apple-silicon/week07.md) | [`week07/`](week07/) |
| 8 | **Midterm** (Weeks 1-7) | [week08](docs/week08.md) | [week08](apple-silicon/week08.md) | – |
| 9 | Cloud storage, MinIO | [week09](docs/week09.md) | [week09](apple-silicon/week09.md) | [`week09/`](week09/) |
| 10 | Networking & security (VPC, IAM, TLS, DDoS) | [week10](docs/week10.md) | [week10](apple-silicon/week10.md) | [`week10/`](week10/) |
| 11 | Serverless & FaaS, OpenFaaS | [week11](docs/week11.md) | [week11](apple-silicon/week11.md) | [`week11/`](week11/) |
| 12 | Distributed systems & microservices | [week12](docs/week12.md) | [week12](apple-silicon/week12.md) | [`week12/`](week12/) |
| 13 | Final project preparation (no separate slides) | [week13](docs/week13.md) | [week13](apple-silicon/week13.md) | – |
| 14 | Flask deployment & monitoring (Prometheus, Grafana) | [week14](docs/week14.md) | [week14](apple-silicon/week14.md) | [`week14/`](week14/) |

Week 8 is the midterm. Week 13 has no separate lecture material; Week 14 comes from the course repository's lab guide.

## Lesson videos

[Week 9](videos/week09.mp4) · [Week 10](videos/week10.mp4) · [Week 11](videos/week11.mp4) · [Week 12](videos/week12.mp4) · [Week 13](videos/week13.mp4) · [Week 14](videos/week14.mp4)

See the [video index](videos/README.md) for topics, runtimes, and Korean SRT subtitles.

## x86 and Apple Silicon

| | x86 (amd64) | Apple Silicon (arm64) |
| --- | --- | --- |
| Vagrant labs (Weeks 4-5) | `Vagrantfile` | `Vagrantfile.arm64` – see [week04](week04/README.md), [week05](week05/README.md) |
| Docker, Kubernetes, OpenFaaS labs | commands in each week's guide (architecture is auto-detected) | [apple-silicon/](apple-silicon/README.md) – OrbStack + Ubuntu 26.04 LTS |

## 2026 command updates

| Area | Change |
| --- | --- |
| MinIO (Week 9) | `quay.io/minio/minio` returns HTTP 401 and `dl.min.io` returns 410, so the image is built from the official GitHub release binary ([`week09/minio.Dockerfile`](week09/minio.Dockerfile)) |
| kubectl / minikube (Week 7) | binary is chosen by CPU architecture (`dpkg --print-architecture`) |
| Images | postgres 17-alpine, mysql 8.4 (arm64), python 3.13/3.14, OpenFaaS `node22` template |
| Compose | `docker compose` (v2), obsolete `version:` key removed |
| Vagrant | forwarded ports bound to `127.0.0.1` |

## Repository layout

```text
README.md / README.ko.md   overview (English / Korean)
docs/                      study notes, exam review, English overview
apple-silicon/             Apple Silicon (OrbStack + Ubuntu 26.04) lab records and scripts
videos/                    Korean lesson videos and subtitles for weeks 9–14
week03/ ... week14/        original lab files and guides
```

## Tools

Git, Heroku CLI, OpenSSH, Vagrant (VirtualBox / Parallels), Docker, Docker Compose, Minikube, kubectl, Helm, OpenFaaS (`faas-cli`, `arkade`), MinIO, Prometheus, Grafana, Python (Flask), shell scripting.
