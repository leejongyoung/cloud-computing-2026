# 8주차 · 중간고사

[목차](README.md) · [← 7주차](week07.md) · [9주차 →](week09.md) · [시험 대비 요약](exam-review.md)

7주차 교안의 예고대로 8주차는 **중간고사**다. 별도 교안은 없다. 범위는 1~7주차다.

## 범위별 핵심 한 줄

| 주차 | 시험에 나오는 핵심 |
| --- | --- |
| 1 | 정의, 온프레미스 비교, **5대 특성**, IaaS·PaaS·SaaS, 배치 모델 |
| 2 | 서비스 모델 5종(+FaaS, CaaS)의 **사용자 관리 범위** 비교 |
| 3 | 퍼블릭·프라이빗·하이브리드·커뮤니티의 장단점, 하이브리드 **통합 패턴**, 선택 기준 |
| 4 | 랙·전력(UPS·PDU·A/B)·냉각·네트워크, **DAS·NAS·SAN**, 프런트엔드/백엔드, **Tier** |
| 5 | 하이퍼바이저 Type 1/2, **VT-x·AMD-V**, **SPT vs EPT/NPT**, **SDN·NFV** |
| 6 | **컨테이너 vs VM**, Docker 구조, 이미지 계층, 네트워크 4모드, 볼륨 |
| 7 | **Compose 한계**, Kubernetes 구조, **Pod·Service·Deployment**, kubectl |

각 주차 정리는 [week01](week01.md) ~ [week07](week07.md), 압축 요약은 [시험 대비 요약](exam-review.md).

## 실습과 연결되는 확인 항목

| 확인 항목 | 앞선 실습의 관찰 |
| --- | --- |
| PaaS와 IaaS | 2주차 Procfile은 앱 실행 명령을 전달한다. 4주차에는 게스트 OS에서 Apache와 서비스 수명 주기를 직접 관리했다. |
| 이미지와 볼륨 | 6주차에 첫 컨테이너를 제거한 뒤에도 두 번째 컨테이너가 같은 Docker 볼륨을 읽었다. |
| Compose와 Kubernetes | 7주차 Compose에서는 Redis를 2개로 확장했고, Kubernetes에서는 Deployment가 원하는 복제본 수에 맞게 Pod를 조정했다. |
| Pod와 Service | Pod가 앱을 실행하고, NodePort Service로 그 앱에 접속했다. |

재확인 명령: [2주차](../apple-silicon/week02.md), [4주차](../apple-silicon/week04.md), [6주차](../apple-silicon/week06.md), [7주차](../apple-silicon/week07.md)
