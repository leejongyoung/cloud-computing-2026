# 4주차 · Apache 프로비저닝

원본 [Vagrant 실습](../week04/vagrant-apache/)의 정적 HTML을 OrbStack의 Ubuntu에 배포했다. Apache 패키지는 공통 [setup.sh](setup.sh)에서 설치한다. 원본 `bootstrap.sh`는 Vagrant 공유 디렉터리 `/vagrant`를 사용하므로 이 환경에서는 Apache 기본 문서 루트에 강의 파일을 설치했다.

**Mac**

```bash
./recipe.sh 04
```

**Ubuntu**

```bash
sudo install -m 0644 ~/course/week04/vagrant-apache/html/index.html /var/www/html/index.html
sudo apache2ctl configtest
sudo systemctl enable --now apache2
cd ~/lab-results
curl -fsS http://127.0.0.1/ > apache.html
cmp /var/www/html/index.html apache.html
```

`Syntax OK`, HTTP 200, `cmp` 종료 코드 0을 확인했다. `AH00558`이 함께 나왔지만 서버 이름 알림이었고 설정 검사와 HTTP 요청은 통과했다. 포트가 응답하지 않으면 `systemctl status apache2`와 `sudo journalctl -u apache2`로 확인한다.
