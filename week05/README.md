# 5주차 · Vagrant 인라인 provisioning: x86 / Apple Silicon 구분

| 환경 | Vagrantfile | 박스 | provider | 실행 |
| --- | --- | --- | --- | --- |
| **x86(amd64)** | `vagrant-arch-lab/Vagrantfile` (원본) | `dreamscapes/archlinux` | VirtualBox | `vagrant up` |
| **Apple Silicon(arm64)** | `vagrant-arch-lab/Vagrantfile.arm64` | `wesdemos/arch-arm` (arm64, Parallels용) | Parallels Desktop Pro/Business | `VAGRANT_VAGRANTFILE=Vagrantfile.arm64 vagrant up --provider parallels` |

```bash
cd week05/vagrant-arch-lab

# x86
vagrant up && vagrant ssh        # 그 뒤 cat hello.txt, nano 확인

# Apple Silicon
vagrant plugin install vagrant-parallels
VAGRANT_VAGRANTFILE=Vagrantfile.arm64 vagrant up --provider parallels
```

흐름은 같다: `vagrant up`(인라인 shell provisioning) → SSH 포트 22→2221 → `/home/vagrant/hello.txt` 확인 → `nano` 설치 확인 → `vagrant halt` → `vagrant destroy`.

## 알아둘 점

- `dreamscapes/archlinux`는 2016.08.07 버전으로 갱신이 멈춘 x86 전용 박스다. 오래된 키와 미러 때문에 `pacman -Sy`가 실패할 수 있다.
- arm64 Arch 박스는 Vagrant Cloud에서 `wesdemos/arch-arm`(2026.06.06, parallels arm64)을 찾았다. VirtualBox용 arm64 Arch 박스는 확인하지 못했다. Arch는 부분 업그레이드를 지원하지 않으므로 arm64 파일은 `pacman -Syu`를 쓴다.
- **Parallels Pro/Business가 없으면** `Vagrantfile.arm64` 상단 주석대로 박스를 `bento/ubuntu-24.04`(VirtualBox·Parallels arm64 제공)로, 설치 명령을 `apt-get install -y nano`로 바꿔 같은 흐름을 연습한다.
- SSH 포트 포워딩(22→2221)은 `host_ip: "127.0.0.1"`로 호스트 안에서만 열었다. 박스에 기본 계정(`vagrant`/`vagrant`)이 있기 때문이다.
- **검증 범위**: Ruby 문법과 박스 제공 여부만 확인했다. 이 Mac은 Parallels 에디션이 Vagrant 미지원이라 `vagrant up`을 실행하지 못했다. OrbStack에서 Arch ARM64를 시도하면 `pacman -Sy openssh`가 OpenSSL 의존성 충돌로 멈췄고(OrbStack 이미지 기준), 그래서 같은 실습을 Ubuntu 26.04 머신에서 진행한 기록이 [apple-silicon/week05.md](../apple-silicon/week05.md)에 있다.
