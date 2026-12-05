# 6주차 · ARM64 Docker 이미지와 볼륨

[setup.sh](setup.sh)에서 Docker 공식 APT 저장소의 `resolute` 및 `arm64` 패키지를 사용했다. OrbStack 게스트에서는 네트워크 준비 단계가 DNS 모니터에서 지연되어 `eth0`의 IPv4 준비를 기준으로 기다리도록 게스트의 systemd 설정을 조정했다.

**Mac**

```bash
./recipe.sh 06
```

**Ubuntu**

```bash
docker version --format 'Docker client={{.Client.Version}} server={{.Server.Version}}'
docker compose version
docker run --rm hello-world
mkdir -p ~/lab-results/gugudan-image
cp ~/course/week06/CaaS-gugudan/gugudan.cpp ~/lab-results/gugudan-image/
cp ~/lab-kit/gugudan.Dockerfile ~/lab-results/gugudan-image/Dockerfile
docker build --tag cloud-course/gugudan:v1 ~/lab-results/gugudan-image
printf '7\nq\n' | docker run --rm -i cloud-course/gugudan:v1
docker volume create cloud-course-w06
docker run --rm -v cloud-course-w06:/lab alpine:3.23 sh -c 'echo volume-ok > /lab/probe'
docker run --rm -v cloud-course-w06:/lab alpine:3.23 cat /lab/probe
```

원본 `gcc:latest` 레이어 다운로드가 길어져 [Alpine 다단계 Dockerfile](gugudan.Dockerfile)로 바꿨다. 동일한 C++ 소스에서 `7 x 9 = 63`이 출력됐다. 첫 컨테이너가 종료된 후 두 번째 컨테이너가 같은 볼륨에서 `volume-ok`를 읽었다.
