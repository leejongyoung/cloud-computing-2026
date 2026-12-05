# 9주차 · MinIO 객체 스토리지와 S3 API

원본 [스토리지 실습](../week09/storage.md)의 Quay 이미지가 HTTP 401, 기존 바이너리 다운로드 주소가 HTTP 410을 반환했다. [tools.sh](tools.sh)는 공식 GitHub 릴리스에서 ARM64에 맞는 서버와 클라이언트를 받아 SHA-256을 검증한다. 실행에는 서버 `RELEASE.2025-09-07T16-13-09Z`, 클라이언트 `RELEASE.2025-08-13T08-35-41Z`를 사용했다.

**Mac**

```bash
./recipe.sh 09
```

**Ubuntu**에서 서버는 사용자 systemd 서비스로 띄웠다. [실습 스크립트](labs.sh)가 `lab.env`를 생성하고 접근 권한을 제한한다. API는 9000, 콘솔은 9001의 루프백 주소를 사용한다.

```bash
cd ~/lab-results/w09
systemctl --user status cloud-week09-minio.service
curl -fsS http://127.0.0.1:9000/minio/health/live
"$HOME/.local/bin/cloud-mc" --config-dir "$PWD/mc" ls cloud
```

스크립트는 환경 파일을 읽어 먼저 `cloud` 별칭을 등록한다. 실제 실행한 객체 작업은 다음과 같다.

```bash
mc() { "$HOME/.local/bin/cloud-mc" --config-dir "$PWD/mc" "$@"; }
mc mb --ignore-existing cloud/storage-lab cloud/storage-backup
mc version enable cloud/storage-lab
mc mirror --overwrite ./test_files cloud/storage-lab/source
mc mirror --overwrite cloud/storage-lab/source ./restored
diff -qr test_files restored
mc ls --versions cloud/storage-lab/versioned.txt
mc mirror --overwrite cloud/storage-lab cloud/storage-backup
mc stat cloud/storage-lab/source/data.json
```

복원 파일은 원본과 바이트가 일치했다. 같은 객체 키에 두 버전을 올려 조회했고, boto3로 Put·Head·Get과 60초 서명 URL을 확인했다. S3 검증 코드는 [labs.sh](labs.sh)의 `week09` 함수에 있다.

컨테이너 경로였던 `/lab/test_files`는 바이너리를 Ubuntu에서 바로 실행할 때 `Unable to stat source`가 났다. `~/lab-results/w09` 기준 상대 경로로 고쳤다. 서버 바이너리와 CLI가 느리게 내려받아졌을 때는 공식 릴리스 자산을 나눠 받은 뒤 다시 SHA-256을 대조했다. [MinIO 공식 배포 안내](https://github.com/minio/minio#source-only-distribution)
