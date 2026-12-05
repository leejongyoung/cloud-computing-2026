# 11주차 · OpenFaaS CE와 인사 함수

[7주차 Minikube](week07.md)의 `cloud-course` 노드를 재사용한다. 원본의 Node.js 18 대신 실행이 확인된 `node22` 템플릿으로 [인사 함수](faas/hello.js)를 빌드했다.

**Mac**

```bash
./recipe.sh faas-build
./recipe.sh 11
```

주요 명령은 [faas/run.sh](faas/run.sh)에 있다. **Ubuntu**에서 Arkade로 CE를 설치하고 Gateway와 Pod를 확인했다.

```bash
test "$(kubectl config current-context)" = cloud-course
arkade install openfaas-ce --set serviceType=ClusterIP --wait
kubectl --context cloud-course -n openfaas rollout status deployment/gateway --timeout=180s
kubectl --context cloud-course -n openfaas get pods
```

이미지 작성에 사용한 명령이다. 스크립트가 함수 디렉터리와 `hello.yml`을 생성하고 로컬 레지스트리 태그를 지정한다.

```bash
cd ~/lab-results/openfaas
faas-cli template store pull node22
faas-cli new hello --lang node22
faas-cli build -f hello.yml
docker push localhost:5500/cloud/hello:v1
```

`docker push` 전에 [배포 스크립트](faas/run.sh)가 레지스트리를 기동한다. Ubuntu Docker는 루프백 5500으로 push하고, Minikube 노드의 containerd는 해당 Docker 네트워크의 게이트웨이로 pull한다.

## 게이트웨이 호출 확인

한 Ubuntu 셸에서 포트를 열어 둔다. 이 포워딩은 `./recipe.sh 11`이 자체적으로 열고 테스트 후 닫는다.

```bash
kubectl --context cloud-course -n openfaas port-forward svc/gateway 8111:8080
```

다른 Ubuntu 셸에서 로그인하고 호출했다. 비밀번호는 Kubernetes Secret에서 읽어 표준 입력으로 전달한다.

```bash
kubectl --context cloud-course -n openfaas get secret basic-auth \
  -o 'jsonpath={.data.basic-auth-password}' |
  base64 -d | faas-cli login --gateway http://127.0.0.1:8111 --username admin --password-stdin
printf 'Ubuntu' | faas-cli invoke hello --content-type text/plain --gateway http://127.0.0.1:8111
curl -fsS -H 'Content-Type: text/plain' --data 'Cloud' http://127.0.0.1:8111/function/hello
```

정상 결과는 각각 `안녕하세요, Ubuntu님!`, `안녕하세요, Cloud님!`이 들어 있는 JSON이었다. 본문의 Content-Type을 생략하고 `curl --data`를 썼을 때 템플릿이 본문을 폼 객체로 읽었다. 텍스트 호출에 `text/plain`을 명시해 해결했다.

`ImagePullBackOff`가 발생하면 [12주차의 레지스트리 진단](week12.md#이미지-pull-문제-해결)을 참조한다. [OpenFaaS CE 배포 문서](https://docs.openfaas.com/deployment/kubernetes/)
