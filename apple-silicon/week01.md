# 1주차 · 오리엔테이션과 공통 환경

강의에서는 온디맨드 프로비저닝, 확장성, 탄력성을 다룬다. 확장성은 늘어난 부하를 수용하는 능력이고, 탄력성은 부하에 맞춰 자원을 늘리고 줄이는 성질이다. 원본에는 1주차 전용 실행 파일이 없다. 아래는 이후 실습을 위해 실제로 만든 공통 환경이다.

## Mac에서 Ubuntu 준비

```bash
orb create --isolated --user lab --memory 8G --cpus 4 --disk 65G ubuntu:resolute cloud-course-2604
orb list
orb -m cloud-course-2604 -u lab -w /home/lab bash -c 'cat /etc/os-release; uname -m'
```

`PRETTY_NAME="Ubuntu 26.04.1 LTS"`와 `aarch64`를 확인했다. Ubuntu 안에서 `dpkg --print-architecture`가 반환하는 패키지 아키텍처 이름은 `arm64`다.

## 설치 초기 점검

처음에는 OrbStack의 `docker.sock`이 열려 있지 않았다. Ubuntu 실습 머신 생성 후에는 Ubuntu 안의 Docker Engine 소켓과 서버 버전으로 설치를 확인했다. Mac의 기본 Docker 컨텍스트는 별도로 확인할 수 있다.

```bash
docker context ls
orb list
./recipe.sh setup
```

`recipe.sh setup`도 머신이 없을 때 같은 옵션으로 생성한다. 머신 목록에 이미 만들고 있는 항목이 표시되면 `running`이 될 때까지 기다린다. 설치 순서는 [setup.sh](setup.sh)와 [tools.sh](tools.sh)에 있다.
