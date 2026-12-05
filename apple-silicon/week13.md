# 13주차 · 9~12주차 복습

기준 커밋의 강의 저장소에는 별도 13주차 자료가 없다. 앞선 실습의 상태를 확인하는 복습 명령을 모았다.

**Ubuntu**

```bash
systemctl --user status cloud-week09-minio.service
docker network ls
kubectl --context cloud-course -n openfaas rollout status deployment/gateway
kubectl --context cloud-course -n openfaas-fn get deployments,pods
```

MinIO는 [9주차](week09.md)의 객체와 서명 URL, Docker 네트워크는 [10주차](week10.md)의 격리 대조군, 함수 호출은 [11주차](week11.md)와 [12주차](week12.md)의 실행 흐름을 복습한다. 10주차 스크립트는 테스트 직후 자체 bridge를 정리한다.
