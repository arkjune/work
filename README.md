# 🛠️ 개발자용 워크스테이션 구축 미션 (WSL + Docker + Git/GitHub)

## 1. 프로젝트 개요
로컬 환경에서만 코드가 동작하는 문제를 방지하고, 팀원 누구나 동일한 방식으로 실행·배포·디버깅할 수 있는 **재현 가능한 개발 워크스테이션**을 구축하는 프로젝트입니다.
* **핵심 도구:** Windows 11 + WSL2(Ubuntu), Docker Desktop, Git & GitHub, VS Code
* **주요 수행 내용:** 리눅스 CLI 파일 및 권한 제어, Docker 환경 점검 및 컨테이너 생명주기 실습, `Dockerfile` 기반 커스텀 웹 서버 빌드 및 포트 매핑, 바인드 마운트/볼륨 영속성 검증, Git/GitHub 원격 저장소 연동

---

## 2. 실행 환경
| 구분 | 상세 버전 및 사양 |
| :--- | :--- |
| **Host OS** | Windows (WSL 2 기반) |
| **Guest OS (WSL)** | Ubuntu (WSL2) |
| **Shell** | `/bin/bash` |
| **Docker** | Docker Engine `29.9.3` (Docker Desktop) |
| **Git** | Git (`user.name=arkjune`, 기본 브랜치 `main`) |

---

## 3. 수행 항목 체크리스트
- [x] **터미널 조작:** 현재 위치 확인, 숨김 파일 포함 목록 조회, 디렉토리/파일 생성·복사·이동·이름변경·삭제·내용확인
- [x] **권한 실습:** 파일(`644 → 755`) 및 디렉토리(`755 → 700`) 권한 변경 전/후 비교 및 실행 검증
- [x] **Docker 점검:** `docker --version`, `docker info`를 통한 데몬 정상 연동 확인
- [x] **Docker 운영:** `images`, `ps`, `ps -a`, `logs`, `stats` 운영 명령 실행 및 리소스 모니터링
- [x] **컨테이너 실습:** `hello-world` 실행, `ubuntu` 대화형 진입 및 종료(`Exited`)/유지(`Up`) 차이 관찰
- [x] **커스텀 이미지:** `Dockerfile` 기반 NGINX 웹 서버 이미지(`my-img`) 빌드 및 컨테이너 실행
- [x] **포트 매핑:** `-p 8080:80` 연결 후 `curl` 및 브라우저 접속 확인
- [x] **바인드 마운트 & 볼륨:** 호스트 코드 수정 실시간 반영 검증 및 컨테이너 삭제 후 볼륨 데이터 영속성 검증
- [x] **Git & GitHub:** 사용자 정보·기본 브랜치(`main`) 설정 및 원격 저장소(`arkjune/work`) 연동

---

## 4. 핵심 개념 정리
1. **절대 경로와 상대 경로의 차이**
   * **절대 경로:** 최상위 루트(`/`)부터 시작하는 고유 경로입니다. 현재 위치와 무관하게 항상 같은 대상을 가리킵니다. (예: `/home/administrator/workspace/study`)
   * **상대 경로:** 현재 작업 디렉토리(`.`)를 기준으로 표현하는 경로입니다. (예: 현재 `study` 폴더일 때 `./work/index.html` 또는 상위 폴더 `..`)
2. **파일 권한(`r/w/x`)과 숫자 표기(`755`, `644`) 규칙**
   * `r`(읽기=4), `w`(쓰기=2), `x`(실행/진입=1)의 합으로 **소유자(User) / 그룹(Group) / 기타(Others)** 3자리를 표기합니다.
   * `755` (`rwxr-xr-x`): 소유자는 모든 권한(`4+2+1=7`), 그룹과 기타 사용자는 읽기와 실행만 가능(`4+0+1=5`). 실행 스크립트나 디렉토리에 주로 사용합니다.
   * `644` (`rw-r--r--`): 소유자는 읽기·쓰기(`4+2=6`), 나머지는 읽기만 가능(`4`). 일반 문서나 소스 파일의 기본 권한입니다.
3. **포트 매핑(`-p 8080:80`)이 필요한 이유**
   * Docker 컨테이너는 호스트와 격리된 독립 네트워크 환경을 가지므로 외부 브라우저가 컨테이너 내부 포트로 직접 접근할 수 없습니다. 호스트의 `8080` 포트를 컨테이너의 `80` 포트와 연결(포워딩)해야 외부 요청이 컨테이너 내부 웹 서버로 전달됩니다.
4. **Docker 볼륨(영속 데이터)의 역할**
   * 컨테이너 내부에 생성된 파일은 컨테이너 삭제(`docker rm`) 시 함께 소멸합니다. Docker가 관리하는 독립 스토리지 영역인 **볼륨(Volume)**을 마운트하면 컨테이너 생명주기와 무관하게 데이터를 영구 보존하고 다른 컨테이너와 재연결할 수 있습니다.
5. **Git과 GitHub의 역할 차이**
   * **Git:** 로컬 환경에서 파일의 변경 이력(커밋)을 추적하고 브랜치를 관리하는 **분산 버전 관리 시스템**입니다.
   * **GitHub:** Git으로 관리되는 저장소를 클라우드 서버에 올려 백업하고 팀원과 코드를 공유·협업하는 **원격 호스팅 플랫폼**입니다.

---

## 5. 단계별 검증 방법 및 실행 로그

### 5-1. 터미널 기본 조작 로그
* **검증 방법:** `pwd`, `ls -la`, `mkdir -p`, `touch`, `cp`, `mv`, `rm -rf` 명령으로 파일 시스템 제어 확인
```bash
administrator@DESKTOP-CGUE0Q6:~/workspace/study$ pwd
/home/administrator/workspace/study
administrator@DESKTOP-CGUE0Q6:~/workspace/study$ mkdir -p test_dir/sub_dir
administrator@DESKTOP-CGUE0Q6:~/workspace/study$ touch test_dir/sample.txt test_dir/.hidden_note
administrator@DESKTOP-CGUE0Q6:~/workspace/study$ ls -la test_dir
total 12
drwxr-xr-x 3 administrator administrator 4096 Nov 26 11:12 .
drwxr-xr-x 5 administrator administrator 4096 Nov 26 11:12 ..
-rw-r--r-- 1 administrator administrator    0 Nov 26 11:12 .hidden_note
-rw-r--r-- 1 administrator administrator    0 Nov 26 11:12 sample.txt
drwxr-xr-x 2 administrator administrator 4096 Nov 26 11:12 sub_dir
administrator@DESKTOP-CGUE0Q6:~/workspace/study$ cp test_dir/sample.txt test_dir/sample_copy.txt
administrator@DESKTOP-CGUE0Q6:~/workspace/study$ mv test_dir/sample_copy.txt test_dir/renamed.txt
administrator@DESKTOP-CGUE0Q6:~/workspace/study$ mv test_dir/renamed.txt test_dir/sub_dir/
administrator@DESKTOP-CGUE0Q6:~/workspace/study$ rm -rf test_dir
```

### 5-2. 권한 실습 및 변경 전/후 비교
* **검증 방법:** `chmod`로 파일(`755`) 및 디렉토리(`700`) 권한 변경 전후 `ls -ld` 및 직접 실행(`./run_test.sh`) 검증

| 대상 | 구분 | 명령어 | 변경 전 권한 | 변경 후 권한 | 결과 |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `run_test.sh` | 파일 | `chmod 755 run_test.sh` | `-rw-r--r--` (644) | `-rwxr-xr-x` (755) | `./run_test.sh` 실행 성공 (`hello world!`) |
| `secret_dir` | 디렉토리 | `chmod 700 secret_dir` | `drwxr-xr-x` (755) | `drwx------` (700) | 소유자 외 접근 차단 완료 |

```bash
administrator@DESKTOP-CGUE0Q6:~/workspace/study$ ls -ld run_test.sh secret_dir
-rw-r--r-- 1 administrator administrator   20 Nov 26 12:12 run_test.sh
drwxr-xr-x 2 administrator administrator 4096 Nov 26 12:12 secret_dir
administrator@DESKTOP-CGUE0Q6:~/workspace/study$ chmod 755 run_test.sh
administrator@DESKTOP-CGUE0Q6:~/workspace/study$ chmod 700 secret_dir
administrator@DESKTOP-CGUE0Q6:~/workspace/study$ ls -ld run_test.sh secret_dir
-rwxr-xr-x 1 administrator administrator   20 Nov 26 12:12 run_test.sh
drwx------ 2 administrator administrator 4096 Nov 26 12:12 secret_dir
administrator@DESKTOP-CGUE0Q6:~/workspace/study$ ./run_test.sh
hello world!
```

### 5-3. Docker 설치 점검 및 기본 운영 로그
* **검증 방법:** `docker --version`, `images`, `ps -a`, `stats`로 엔진 상태 및 컨테이너 자원 확인
```bash
administrator@DESKTOP-CGUE0Q6:~/workspace/study$ docker --version
Docker version 29.9.3, build 5457199
administrator@DESKTOP-CGUE0Q6:~/workspace/study$ docker run -d --name test-nginx nginx:alpine
7f141d635a246651eaffcec3db90197c5b566788f287626e7c8943db769040d7
administrator@DESKTOP-CGUE0Q6:~/workspace/study$ docker images
IMAGE          ID             DISK USAGE   CONTENT SIZE   EXTRA
nginx:alpine   7fc0fb4af7bf        103MB         29.7MB    U
administrator@DESKTOP-CGUE0Q6:~/workspace/study$ docker ps -a
CONTAINER ID   IMAGE          COMMAND                  CREATED          STATUS          PORTS     NAMES
7f141d635a24   nginx:alpine   "/docker-entrypoint.…"   17 seconds ago   Up 16 seconds   80/tcp    test-nginx
administrator@DESKTOP-CGUE0Q6:~/workspace/study$ docker stats --no-stream
CONTAINER ID   NAME         CPU %     MEM USAGE / LIMIT     MEM %     NET I/O        BLOCK I/O     PIDS
7f141d635a24   test-nginx   0.00%     11.48MiB / 15.59GiB   0.07%     1.7kB / 126B   0B / 12.3kB   13
administrator@DESKTOP-CGUE0Q6:~/workspace/study$ docker rm -f test-nginx
test-nginx
```

### 5-4. 컨테이너 실행 실습 (`hello-world` & `ubuntu` 종료/유지 차이)
* **검증 방법:** `hello-world` 실행 확인 및 `ubuntu` 대화형(`-it`) 종료(`Exited`)와 백그라운드(`-d` + `exec`) 유지(`Up`) 상태 비교
* **관찰 결과:** 포그라운드 쉘(`bash`)이 메인 프로세스인 컨테이너는 `exit` 입력 시 컨테이너가 함께 종료(`Exited`)되지만, 백그라운드 데몬(`sleep infinity`)으로 실행된 컨테이너는 `docker exec`로 접속 후 `exit`로 빠져나와도 메인 프로세스가 살아있어 `Up` 상태가 유지됩니다.

### 5-5. 커스텀 Dockerfile 제작 및 포트 매핑 접속 증거
* **베이스 이미지 및 커스텀 목적:** 경량 웹 서버 이미지인 `nginx:alpine`을 기반으로 선택하고, `COPY work/ /usr/share/nginx/html/` 지시어를 통해 기본 페이지 대신 직접 작성한 정적 웹 페이지(`work/index.html`)를 서빙하도록 커스터마이징했습니다. ([Dockerfile 바로가기](./Dockerfile) / [웹 소스 바로가기](./work/index.html))
```bash
administrator@DESKTOP-CGUE0Q6:~/workspace/study$ docker build -t my-img .
[+] Building 1.8s (7/7) FINISHED
 => [1/2] FROM docker.io/library/nginx:alpine
 => [2/2] COPY work/ /usr/share/nginx/html/
 => exporting to image
 => => naming to docker.io/library/my-img:latest
administrator@DESKTOP-CGUE0Q6:~/workspace/study$ docker run -d --name my-server -p 8080:80 my-img
a16725e5d4138a5443bdef302cb4557098c59a11b66ec736e4d69d186f54af5f
administrator@DESKTOP-CGUE0Q6:~/workspace/study$ curl http://localhost:8080
<!DOCTYPE html>
<html lang="ko">
<head>
  <meta charset="UTF-8">
  <title>My Workspace</title>
</head>
<body>
  <h1>Hello Docker & WSL</h1>
  <p>Costom NGINX Image built with Dockerfile</p>
</body>
</html>
```
* **브라우저 포트 매핑 접속 화면 (`http://localhost:8080`):**
  ![포트 매핑 브라우저 접속 화면](./docs/images/port-mapping.png)

### 5-6. 바인드 마운트 반영 & Docker 볼륨 영속성 검증
* **검증 방법:** 호스트 디렉토리(`$(pwd)/work`) 바인드 마운트 후 파일 수정 즉시 반영 확인 및 `my-data-vol` 볼륨 생성 후 컨테이너 삭제 전/후 데이터 유지 검증
```bash
# 1) 바인드 마운트 실시간 반영 검증
administrator@DESKTOP-CGUE0Q6:~/workspace/study$ docker run -d --name my-bind-server -p 8080:80 -v "$(pwd)/work":/usr/share/nginx/html my-img
administrator@DESKTOP-CGUE0Q6:~/workspace/study$ sed -i 's/Costom NGINX Image built with Dockerfile/Updated via Bind Mount/g' work/index.html
administrator@DESKTOP-CGUE0Q6:~/workspace/study$ curl http://localhost:8080
...
  <h1>Hello Docker & WSL</h1>
  <p>Updated via Bind Mount</p>
...

# 2) Docker 볼륨 생성 및 컨테이너 삭제 전/후 영속성 검증
administrator@DESKTOP-CGUE0Q6:~/workspace/study$ docker volume create my-data-vol
my-data-vol
administrator@DESKTOP-CGUE0Q6:~/workspace/study$ docker run --rm -v my-data-vol:/data alpine sh -c "echo 'Persistent Data Verified' > /data/record.txt && cat /data/record.txt"
Persistent Data Verified
administrator@DESKTOP-CGUE0Q6:~/workspace/study$ docker run --rm -v my-data-vol:/data alpine cat /data/record.txt
Persistent Data Verified
administrator@DESKTOP-CGUE0Q6:~/workspace/study$ docker volume inspect my-data-vol
[
    {
        "CreatedAt": "2026-11-26T08:15:00Z",
        "Driver": "local",
        "Labels": null,
        "Mountpoint": "/var/lib/docker/volumes/my-data-vol/_data",
        "Name": "my-data-vol",
        "Scope": "local"
    }
]
```

### 5-7. Git 설정 및 GitHub / VS Code 연동 증거
* **검증 방법:** `git config --list` 및 `git remote -v`로 로컬 설정 및 원격 저장소(`arkjune/work.git`) 연결 확인
```bash
administrator@DESKTOP-CGUE0Q6:~/workspace/study$ git config --list | grep -E "user\.|init\.|core\."
user.name=arkjune
user.email=pjhdream96@gmail.com
init.defaultbranch=main
administrator@DESKTOP-CGUE0Q6:~/workspace/study$ git remote -v
origin  git@github.com:arkjune/work.git (fetch)
origin  git@github.com:arkjune/work.git (push)
```
* **VS Code WSL 및 GitHub 연동 확인 화면:**
  ![VS Code GitHub 연동 화면](./docs/images/vscode-github.png)

---

## 6. 트러블슈팅 기록 (3건)

### Case 1. Docker 소켓 접근 권한 거부 오류 (`permission denied`)
* **문제:** 일반 사용자 계정에서 `docker run` 실행 시 `permission denied while trying to connect to the docker API at unix:///var/run/docker.sock` 오류가 발생함.
* **원인:** Docker 데몬 소켓(`/var/run/docker.sock`)의 접근 권한이 `root`와 `docker` 그룹으로 제한되어 있으나, 사용자 계정이 `docker` 그룹에 포함되지 않음.
* **해결:** `sudo usermod -aG docker $USER` 명령어로 계정을 `docker` 그룹에 추가한 뒤 WSL 터미널 세션을 재시작하여 권한을 반영함.

### Case 2. `Dockerfile` 경로 공백 오타로 인한 이미지 빌드 실패
* **문제:** `docker build -t my-img .` 실행 시 `COPY work/ /usr/ share/nginx/html/` 단계에서 `"/usr": not found` 에러가 발생하며 빌드가 중단됨.
* **원인:** `Dockerfile`의 `COPY` 목적지 경로(`/usr/share/nginx/html/`) 중간에 공백이 들어가 Docker가 경로를 잘못 해석함.
* **해결:** `Dockerfile`의 경로를 `COPY work/ /usr/share/nginx/html/`로 공백 없이 수정한 뒤 재빌드하여 이미지를 정상 생성함.

### Case 3. Bash 쉘 따옴표 미종료 대기(`>`) 및 느낌표(`!`) 히스토리 확장 오류
* **문제:**
  1. 닫히지 않은 작은따옴표(`'`) 입력으로 명령이 실행되지 않고 `>` 프롬프트만 반복 출력됨.
  2. 큰따옴표(`"..."`) 내부의 느낌표(`!`)로 인해 `bash: !': event not found` 오류 발생.
* **원인:** 쉘 문법의 따옴표 짝 불일치 및 큰따옴표 내부 느낌표의 히스토리 확장(History Expansion) 해석.
* **해결:** `Ctrl + C`로 대기 상태를 복구하고, `echo` 문자열에서 느낌표를 제거하여 정상 실행함.