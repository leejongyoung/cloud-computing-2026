# 2주차 · 클라우드 서비스 모델

[목차](README.md) · [← 1주차](week01.md) · [3주차 →](week03.md) · [시험 대비 요약](exam-review.md)

> 교안: `week02.pdf` · 실습 기록: [apple-silicon/week02.md](../apple-silicon/week02.md)

서비스 모델은 IT 자원을 서비스(aaS)로 제공하는 방식이다. 1주차의 3가지(IaaS·PaaS·SaaS)에 **FaaS**와 **CaaS**가 더해진다.

## 모델별 정리

| 모델 | 제공하는 것 | 사용자가 하는 일 | 예 | 특징 |
| --- | --- | --- | --- | --- |
| **IaaS** | 가상화된 서버·저장소·네트워크 | OS, 미들웨어, 앱을 직접 설치·운영 | AWS EC2, Azure VM, Google Compute Engine | 자원 확장 유연, 다양한 OS 지원 |
| **PaaS** | 앱 개발·배포 플랫폼 (OS, DB, 런타임, 개발 도구) | 앱 코드와 설정 | Google App Engine, Azure App Service, Heroku | 개발 효율 높음, 서버·OS 관리 불필요 |
| **SaaS** | 완성된 소프트웨어 | 사용만 함(설치 없음) | Gmail, Microsoft 365, Salesforce, Dropbox | 유지보수·업데이트 불필요, 언제 어디서나 접근 |
| **FaaS** | 이벤트에 반응해 **함수 단위** 코드를 실행하는 서버리스 환경 | 함수 코드 | AWS Lambda, Azure Functions, Google Cloud Functions | 자동 확장, **실행당 과금**, 이벤트 기반 앱에 적합 |
| **CaaS** | 컨테이너 관리·오케스트레이션을 서비스로 제공 | 컨테이너 이미지, 앱 설정 | AWS ECS, Google Kubernetes Engine, Azure Kubernetes Service | 마이크로서비스 지원, 이식성 높음, 확장·업데이트 자동화 |

## 한눈에 비교 (교안 표)

| 구분 | IaaS | PaaS | SaaS | FaaS | CaaS |
| --- | --- | --- | --- | --- | --- |
| 주 사용자 | IT 운영자, 개발자 | 개발자, DevOps | 일반 사용자 | 개발자 | 개발자, DevOps |
| 사용자가 관리 | OS·미들웨어·앱 직접 | 앱 코드와 데이터만 | 없음 | 함수 코드 | 컨테이너 이미지, 앱 설정 |
| 주 사용 사례 | 인프라 임대, 개발·테스트 | 앱 개발·배포 | 생산성·업무 도구 | 이벤트 기반 처리 | 마이크로서비스 오케스트레이션·배포 |
| 유연성 | 높음 | 높음 | 제한적 | 매우 높음 | 매우 높음 |

## 정리 포인트

- 관리 책임: **IaaS가 가장 크고 SaaS가 가장 작다.**
- PaaS는 *앱 코드 + 데이터*, CaaS는 *컨테이너 이미지 + 설정*을 맡는다.
- FaaS는 서버를 프로비저닝·관리하지 않고 **이벤트가 올 때만** 함수가 실행된다.

## 실습: Flask를 PaaS(Heroku)로

앱(`app.py`), `requirements.txt`, `Procfile`(실행 명령 선언)을 준비하면 PaaS가 이를 받아 실행한다. 핵심은 **Procfile이 앱 실행 방법을 플랫폼에 전달**한다는 점이다. 자세한 실행 결과는 [apple-silicon/week02.md](../apple-silicon/week02.md).

## 복습 질문 (교안) — 예시 답안

1. **각 모델을 한 문장으로.** IaaS=가상 인프라 임대, PaaS=앱 개발·배포 플랫폼, SaaS=완성 소프트웨어, FaaS=이벤트로 실행되는 함수, CaaS=컨테이너 관리 서비스.
2. **특정 시나리오에서 SaaS의 장점.** 소규모 팀이 메일·문서 협업이 필요할 때, 설치·유지보수 없이 즉시 쓰고 어디서나 접근할 수 있다.
