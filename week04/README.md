# 4주차 · Vagrant Apache: x86 / Apple Silicon 구분

같은 `bootstrap.sh`와 `html/`을 쓰고 Vagrantfile만 CPU 아키텍처에 따라 나눈다.

| 환경 | Vagrantfile | 박스 | provider | 실행 |
| --- | --- | --- | --- | --- |
| **x86(amd64)** Windows·Linux·Intel Mac | `Vagrantfile` (원본) | `bento/ubuntu-24.04` (amd64) | VirtualBox | `vagrant up` |
| **Apple Silicon(arm64)** | `Vagrantfile.arm64` | `bento/ubuntu-24.04` (arm64) | VirtualBox 7.1 이상 또는 Parallels Desktop Pro/Business | `VAGRANT_VAGRANTFILE=Vagrantfile.arm64 vagrant up --provider virtualbox` |

```bash
cd week04/vagrant-apache

# x86
vagrant up

# Apple Silicon (Parallels는 vagrant plugin install vagrant-parallels 필요)
VAGRANT_VAGRANTFILE=Vagrantfile.arm64 vagrant up --provider virtualbox
```

확인: `http://localhost:8080` 또는 `http://192.168.33.10`, 정리: `vagrant destroy`. 다른 이름의 Vagrantfile을 쓰면 이후 `vagrant ssh`, `vagrant destroy`에도 같은 `VAGRANT_VAGRANTFILE=...`를 붙인다.

## 알아둘 점

- `bento/ubuntu-24.04`는 virtualbox·parallels·vmware_desktop·utm 모두 amd64와 arm64를 제공한다(Vagrant Cloud 확인). `box_architecture = "arm64"`로 아키텍처를 지정한다.
- macOS·Linux 호스트의 VirtualBox는 호스트 전용 네트워크를 `192.168.56.0/21`로 제한한다. `192.168.33.10`을 쓰려면 `/etc/vbox/networks.conf`에 `* 192.168.33.0/24`를 추가하거나 `private_network` IP를 이 범위 안으로 바꾼다. x86과 arm64 모두 해당한다.
- Apple Silicon의 VirtualBox는 arm64 게스트만 실행한다. amd64 박스는 실행되지 않는다.
- 포트 포워딩은 `host_ip: "127.0.0.1"`로 이 Mac(호스트) 안에서만 접근하게 했다. 박스에는 기본 계정(`vagrant`/`vagrant`)이 있어 모든 인터페이스에 열면 같은 네트워크의 다른 기기가 접근할 수 있다.
- **검증 범위**: Vagrantfile의 Ruby 문법과 박스·아키텍처 제공 여부(Vagrant Cloud API)만 확인했다. 이 Mac의 Parallels Desktop은 Vagrant를 지원하지 않는 에디션(Pro/Business 아님)이고 VirtualBox는 설치하지 않아 `vagrant up`은 실행하지 못했다. 같은 실습을 VirtualBox 대신 OrbStack의 Ubuntu 26.04에서 실행한 결과는 [apple-silicon/week04.md](../apple-silicon/week04.md)에 있다.
