# Spark-on-YARN 학습 클러스터

Docker 기반의 Hadoop/YARN 클러스터에서 Apache Spark를 실습하는 프로젝트입니다.

## 아키텍처

```
┌──────────────────────────────────────────────────────┐
│                   Docker Network                     │
│                                                      │
│  ┌────────────┐  ┌─────────────────┐                 │
│  │  namenode   │  │ resourcemanager  │                │
│  │ (HDFS 마스터)│  │ (YARN 마스터)    │                │
│  └────────────┘  └─────────────────┘                 │
│                                                      │
│  ┌──────────┐  ┌──────────┐  ┌──────────┐           │
│  │ worker-1  │  │ worker-2  │  │ worker-3  │          │
│  │ DataNode  │  │ DataNode  │  │ DataNode  │          │
│  │ NodeMgr   │  │ NodeMgr   │  │ NodeMgr   │          │
│  └──────────┘  └──────────┘  └──────────┘           │
│                                                      │
│  ┌────────────────┐                                  │
│  │ spark-history   │                                  │
│  │ (Job 이력 조회)  │                                  │
│  └────────────────┘                                  │
└──────────────────────────────────────────────────────┘
```

## 기술 스택

| 구성 요소 | 버전 |
|-----------|------|
| Hadoop    | 3.4.1 |
| Spark     | 3.5.5 |
| Scala     | 2.12 |
| JDK       | Eclipse Temurin 11 |

## 빠른 시작

```bash
# 1. 베이스 Docker 이미지 빌드
make build

# 2. 클러스터 시작
make up

# 3. 클러스터 상태 확인
make status
```

## Web UI

| 서비스 | URL |
|--------|-----|
| HDFS NameNode | http://localhost:9870 |
| YARN ResourceManager | http://localhost:8088 |
| Spark History Server | http://localhost:18080 |

## 예제 앱

### WordCount

분산 컴퓨팅의 "Hello World". HDFS에서 텍스트를 읽어 단어별 빈도를 계산합니다.

```bash
# JAR 빌드
make build-wordcount

# Client 모드로 실행 (로그를 터미널에서 직접 확인)
make submit-wc-client

# Cluster 모드로 실행 (YARN UI에서 상태 확인)
make submit-wc-cluster
```

### PiEstimate

몬테카를로 방법으로 Pi 값을 추정합니다. HDFS I/O 없이 순수 연산만 수행하므로 YARN 리소스 할당 테스트에 적합합니다.

```bash
# JAR 빌드
make build-pi

# 실행
make submit-pi
```

## Make 명령어 정리

### 클러스터 관리

| 명령어 | 설명 |
|--------|------|
| `make build` | 베이스 Docker 이미지 빌드 |
| `make up` | 클러스터 시작 |
| `make down` | 클러스터 중지 (데이터 보존) |
| `make clean` | 클러스터 중지 + 모든 데이터 삭제 |
| `make status` | 클러스터 상태 확인 |
| `make logs` | 전체 로그 팔로우 |

### 데이터 & 앱

| 명령어 | 설명 |
|--------|------|
| `make upload-data` | 샘플 데이터를 HDFS에 업로드 |
| `make build-wordcount` | WordCount JAR 빌드 |
| `make build-pi` | PiEstimate JAR 빌드 |
| `make submit-wc-client` | WordCount (Client 모드) |
| `make submit-wc-cluster` | WordCount (Cluster 모드) |
| `make submit-pi` | PiEstimate 실행 |

### 유틸리티

| 명령어 | 설명 |
|--------|------|
| `make shell` | namenode 컨테이너에 bash 접속 |
| `make spark-shell` | Spark REPL (인터랙티브 Scala) |
| `make hdfs-ls` | HDFS 파일 목록 확인 |

## 프로젝트 구조

```
spark-study/
├── apps/                        # Spark 애플리케이션 소스
│   ├── wordcount/               #   WordCount (Scala/SBT)
│   └── pi-estimate/             #   PiEstimate (Scala/SBT)
├── conf/
│   ├── hadoop/                  # Hadoop 설정 (core-site, hdfs-site, yarn-site 등)
│   └── spark/                   # Spark 설정 (spark-defaults, log4j2 등)
├── data/input/                  # 샘플 입력 데이터
├── docker/
│   ├── base/                    # 베이스 이미지 (Hadoop + Spark)
│   ├── namenode/                # NameNode 시작 스크립트
│   ├── resourcemanager/         # ResourceManager 시작 스크립트
│   ├── spark-history/           # Spark History Server 시작 스크립트
│   └── worker/                  # Worker (DataNode + NodeManager) 시작 스크립트
├── scripts/                     # Job 제출 헬퍼 스크립트
├── docker-compose.yml           # 클러스터 정의
└── Makefile                     # 통합 관리 명령어
```

## Client 모드 vs Cluster 모드

| | Client 모드 | Cluster 모드 |
|--|------------|-------------|
| Driver 위치 | spark-submit 실행 머신 | YARN NodeManager |
| stdout/stderr | 터미널에서 직접 확인 | YARN UI에서 확인 |
| 용도 | 개발/디버깅 | 프로덕션 |
| Spark UI | http://localhost:4040 | YARN UI에서 링크 |
