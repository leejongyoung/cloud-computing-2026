# 14주차 · Flask 배포와 관측 (통합 실습)

[목차](README.md) · [← 13주차](week13.md) · – · [시험 대비 요약](exam-review.md)

14주차는 I-Class 교안이 아니라 강의 저장소의 실습 자료(`week14/week14-lab.md`)가 출처다. 실행 기록은 [apple-silicon/week14.md](../apple-silicon/week14.md).

## 무엇을 하는가

| 단계 | 내용 |
| --- | --- |
| Compose | Flask + PostgreSQL + Redis + Prometheus + Grafana를 한 번에 실행 |
| Kubernetes | Flask를 Deployment(복제본 3개) + NodePort Service로 배포 |
| 검증 | HTTP 응답, 복제본 Ready, Prometheus 지표 수집, Grafana 패널 |

## 구성요소 역할

| 구성요소 | 역할 |
| --- | --- |
| Flask | 앱. `/health`, `/api/hello`, `/api/process`, `/metrics`(지표 노출), `/error`(의도적 500) |
| PostgreSQL | DB. SQL로 확인 |
| Redis | 캐시. `PING`으로 확인 |
| Prometheus | Flask의 `/metrics`를 주기적으로 **수집(scrape)** — pull 방식 |
| Grafana | Prometheus를 데이터 소스로 **시각화** |

흐름: **Flask → `/metrics` 노출 → Prometheus 수집 → Grafana 대시보드** (12주차 관측성 개념의 실습판)

## 대시보드 패널 (PromQL)

| 패널 | PromQL |
| --- | --- |
| 요청률 | `sum(rate(flask_requests_total[5m]))` |
| 5xx 응답 비율(%) | `100 * sum(rate(flask_requests_total{status=~"5.."}[5m])) / clamp_min(sum(rate(flask_requests_total[5m])), 1e-9)` |
| 처리 중 요청 수 | `flask_active_requests` |

## 시험 포인트

- **readiness vs liveness**: `/ready`는 트래픽을 받을 준비가 됐는지(실패 시 서비스에서 제외), `/health`는 살아 있는지(실패 시 재시작)
- **NodePort**: 노드의 정해진 포트(여기서는 30500)로 외부 접근 — 개발·테스트용
- **Deployment 복제본**: 3개 Pod가 `3/3` Ready이면 원하는 상태에 도달한 것
- **배포 성공 ≠ 앱 정상 ≠ 지표 수집**: 컨테이너가 떴다고 DB 연결·요청 처리가 성공했다고 볼 수 없다. 각각 다른 관찰로 확인한다.
- Prometheus는 **HTTP `/metrics`**를 긁는다. PostgreSQL의 5432는 DB 프로토콜 포트이므로 scrape 대상이 아니다.
