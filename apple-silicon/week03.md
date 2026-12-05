# 3주차 · OpenSSH와 Git

**Mac**

```bash
./recipe.sh 03
```

**Ubuntu**에서 실습용 sshd 설정을 검사하고 루프백 2223 포트에 임시 서비스로 띄웠다. 아래 명령은 [labs.sh의 week03 함수](labs.sh)에서 `sshd_config`와 `known_hosts`를 생성한 후 실행된다.

```bash
sshdir="$HOME/lab-results/ssh"
sudo /usr/sbin/sshd -t -f "$sshdir/sshd_config"
sudo systemd-run --unit=cloud-week03-ssh --collect --property=RuntimeMaxSec=120s \
  /usr/sbin/sshd -D -e -f "$sshdir/sshd_config"
ssh -p 2223 -i "$sshdir/id_ed25519" -o BatchMode=yes -o IdentitiesOnly=yes \
  -o ConnectionAttempts=4 -o StrictHostKeyChecking=yes \
  -o "UserKnownHostsFile=$sshdir/known_hosts" "$USER@127.0.0.1" \
  'echo "OpenSSH authenticated: $(id -un)"'
```

초기 시도는 `Permission denied (publickey)`로 끝났다. sshd 로그에 잠긴 계정이라는 메시지가 있어 테스트 설정에 `UsePAM yes`를 적용했다. 이후에도 `PasswordAuthentication no`를 유지하고 공개 키로 접속했다.

```bash
sudo journalctl -u cloud-week03-ssh.service --no-pager -n 25
cd ~/lab-results
git -C git-demo push "$PWD/git-remote.git" main
test "$(git -C git-demo rev-parse HEAD)" = "$(git --git-dir=git-remote.git rev-parse refs/heads/main)"
```

실습용 커밋 `c29597e`가 로컬 bare remote의 `main`에 들어갔다. SSH 키와 호스트 키 검증 파일은 Ubuntu의 실습 디렉터리에 생성한다.
