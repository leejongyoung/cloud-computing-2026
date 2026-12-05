# 2주차 · Flask와 PaaS 실행 계약

**Mac**

```bash
./recipe.sh 02
```

**Ubuntu**에서 [Procfile](week02/Procfile)의 `web` 명령을 실행한 부분이다.

```bash
cd ~/lab-kit/week02
python3 -m venv ~/lab-results/paas-venv
~/lab-results/paas-venv/bin/pip install -r requirements.txt
export PORT=8022
PATH="$HOME/lab-results/paas-venv/bin:$PATH" bash -c "exec $(sed -n 's/^web: //p' Procfile)"
```

다른 Ubuntu 셸에서 HTTP 200과 본문 `Hello from PaaS on Heroku!`를 확인했다.

```bash
curl -fsS --retry 25 --retry-all-errors --retry-delay 2 http://127.0.0.1:8022/
```

서버가 소켓을 열기 전에 요청하면 `curl: (7) Failed to connect`가 나올 수 있다. Gunicorn의 `Listening at` 메시지 이후에는 같은 요청이 성공했다. 실행 스크립트는 응답 검증 후 Gunicorn을 종료한다.

Heroku 실서버 배포는 계정 검증과 과금 절차가 필요해 Gunicorn과 Procfile을 로컬에서 검증했다. [Heroku 계정 검증](https://devcenter.heroku.com/articles/account-verification)
