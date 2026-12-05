# 5주차 · 머신 수명 주기와 자원 제한

원본 [Arch Linux Vagrant 실습](../week05/vagrant-arch-lab/)에 대응해 별도 머신에 패키지와 확인용 파일을 설치했다. OrbStack에서 Arch ARM64를 먼저 시도했으나 이미지 초기화 중 `pacman -Sy openssh`가 OpenSSL 의존성 충돌로 종료됐다. 새 Ubuntu 26.04 머신에서 나머지 실습을 진행했다.

**Mac**

```bash
./recipe.sh 05
```

생성과 재시작에 사용한 명령이다. 한 번 만든 뒤에는 `./recipe.sh 05`가 같은 실습 머신을 재사용한다.

```bash
orb create --isolated --user lab --memory 1G --cpus 1 --disk 8G ubuntu:resolute cloud-course-w05
orb -m cloud-course-w05 -u lab -w /home/lab bash -s < week05.sh
orb stop cloud-course-w05
orb start cloud-course-w05
orb -m cloud-course-w05 -u lab -w /home/lab cat hello.txt
orb stop cloud-course-w05
```

[week05.sh](week05.sh)는 `sudo apt-get install -y nano`로 nano를 설치하고 `cpu.max`와 `memory.max`를 확인한다. 실제 값은 CPU `100000 100000`, 메모리 `1073741824`바이트였다. 재시작 후에도 `Hello~ IaaS: Provisioned!`가 출력됐다.
