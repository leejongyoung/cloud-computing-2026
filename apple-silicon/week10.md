# 10주차 · Docker 네트워크 격리

**Mac**

```bash
./recipe.sh 10
```

**Ubuntu**에서 기본 bridge와 `--internal` bridge를 만들었다. [labs.sh의 week10 함수](labs.sh)는 검증이 끝나면 이 실습에서 만든 컨테이너와 네트워크만 정리한다.

```bash
docker network create cloud-w10-public
docker network create --internal cloud-w10-isolated
docker run -d --name cloud-w10-web --network cloud-w10-public -p 127.0.0.1:8010:80 nginx:alpine
docker run -d --name cloud-w10-db --network cloud-w10-public redis:7-alpine
docker run -d --name cloud-w10-isolated-web --network cloud-w10-isolated nginx:alpine
curl -fsS http://127.0.0.1:8010/
docker run --rm --network cloud-w10-public alpine:3.23 wget -qO /dev/null http://cloud-w10-web:80
docker run --rm --network cloud-w10-public redis:7-alpine redis-cli -h cloud-w10-db ping
docker run --rm --network cloud-w10-isolated alpine:3.23 wget -qO /dev/null http://cloud-w10-isolated-web
private_ip=$(docker inspect -f '{{range .NetworkSettings.Networks}}{{.IPAddress}}{{end}}' cloud-w10-isolated-web)
docker run --rm --network cloud-w10-public alpine:3.23 wget -T 3 -qO /dev/null "http://$private_ip"
docker port cloud-w10-db
```

같은 네트워크에서는 컨테이너 이름으로 HTTP 요청과 Redis `PING`이 성공했다. 내부 네트워크 안에서 내부 웹 서비스로 요청한 대조군도 성공했다. 외부 bridge에서 내부 웹의 IP를 직접 지정했을 때 `wget: download timed out`이 나왔고, `docker port cloud-w10-db`에는 게시된 포트가 없었다. 원본의 MySQL 5.7 대신 앞선 실습에서 실행한 Redis를 내부 서비스로 사용했다.
