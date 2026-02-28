# ============================================================
# Spark-on-YARN 학습 클러스터 Makefile
# ============================================================
# 사용법: make <target>
#
#   make build          베이스 Docker 이미지 빌드
#   make up             클러스터 시작
#   make down           클러스터 중지 (데이터 보존)
#   make clean          클러스터 중지 + 모든 데이터 삭제
#   make status         클러스터 상태 확인
#   make logs           전체 로그 팔로우
#
#   make upload-data    샘플 데이터를 HDFS에 업로드
#   make build-wordcount   WordCount JAR 빌드
#   make build-pi          PiEstimate JAR 빌드
#   make submit-wc-client  WordCount를 client 모드로 실행
#   make submit-wc-cluster WordCount를 cluster 모드로 실행
#   make submit-pi         PiEstimate 실행
#   make shell             namenode에 bash 접속
# ============================================================

.PHONY: build up down clean status logs upload-data \
        build-wordcount build-pi \
        submit-wc-client submit-wc-cluster submit-pi \
        shell hdfs-ls

# ---- 클러스터 관리 ----

build:
	docker compose build namenode
	@echo ""
	@echo "=== 베이스 이미지 빌드 완료 ==="

up:
	docker compose up -d
	@echo ""
	@echo "=== 클러스터 시작 중... (약 30-60초 소요) ==="
	@echo ""
	@echo "Web UI:"
	@echo "  HDFS NameNode:     http://localhost:9870"
	@echo "  YARN ResourceMgr:  http://localhost:8088"
	@echo "  Spark History:     http://localhost:18080"

down:
	docker compose down

clean:
	docker compose down -v
	@echo "=== 모든 데이터가 삭제되었습니다 ==="

status:
	@./scripts/check-cluster-health.sh

logs:
	docker compose logs -f

# 특정 서비스 로그 보기
logs-%:
	docker compose logs -f $*

# ---- HDFS 작업 ----

upload-data:
	docker exec namenode hdfs dfs -mkdir -p /user/root/input
	docker exec namenode hdfs dfs -put -f /data/input/sample.txt /user/root/input/
	@echo "=== 샘플 데이터 HDFS 업로드 완료 ==="

hdfs-ls:
	docker exec namenode hdfs dfs -ls -R /user/root/

# ---- Scala 앱 빌드 ----
# hseeberger/scala-sbt 이미지를 사용하여 컨테이너 내에서 빌드

build-wordcount:
	docker run --rm \
	  -v $(CURDIR)/apps/wordcount:/app \
	  -w /app \
	  sbtscala/scala-sbt:eclipse-temurin-jammy-11.0.22_7_1.9.8_2.12.18 \
	  sbt assembly
	@echo ""
	@echo "=== WordCount JAR 빌드 완료 ==="
	@echo "JAR: apps/wordcount/target/scala-2.12/spark-wordcount-1.0.0.jar"

build-pi:
	docker run --rm \
	  -v $(CURDIR)/apps/pi-estimate:/app \
	  -w /app \
	  sbtscala/scala-sbt:eclipse-temurin-jammy-11.0.22_7_1.9.8_2.12.18 \
	  sbt assembly
	@echo ""
	@echo "=== PiEstimate JAR 빌드 완료 ==="
	@echo "JAR: apps/pi-estimate/target/scala-2.12/spark-pi-estimate-1.0.0.jar"

# ---- Spark Job 제출 ----

submit-wc-client: upload-data
	@echo "=== WordCount (YARN Client 모드) ==="
	docker exec -it namenode spark-submit \
	  --class com.sparkstudy.WordCount \
	  --master yarn \
	  --deploy-mode client \
	  --driver-memory 1g \
	  --executor-memory 1g \
	  --num-executors 2 \
	  /apps/wordcount/target/scala-2.12/spark-wordcount-1.0.0.jar \
	  hdfs://namenode:9000/user/root/input/sample.txt \
	  hdfs://namenode:9000/user/root/output/wordcount-client-$$(date +%s)

submit-wc-cluster: upload-data
	@echo "=== WordCount (YARN Cluster 모드) ==="
	@echo "상태 확인: http://localhost:8088"
	docker exec -it namenode spark-submit \
	  --class com.sparkstudy.WordCount \
	  --master yarn \
	  --deploy-mode cluster \
	  --driver-memory 1g \
	  --executor-memory 1g \
	  --num-executors 2 \
	  /apps/wordcount/target/scala-2.12/spark-wordcount-1.0.0.jar \
	  hdfs://namenode:9000/user/root/input/sample.txt \
	  hdfs://namenode:9000/user/root/output/wordcount-cluster-$$(date +%s)

submit-pi:
	@echo "=== PiEstimate (YARN Client 모드) ==="
	docker exec -it namenode spark-submit \
	  --class com.sparkstudy.PiEstimate \
	  --master yarn \
	  --deploy-mode client \
	  --driver-memory 1g \
	  --executor-memory 1g \
	  --num-executors 2 \
	  /apps/pi-estimate/target/scala-2.12/spark-pi-estimate-1.0.0.jar \
	  1000000

# ---- 유틸리티 ----

shell:
	docker exec -it namenode bash

# spark-shell 실행 (인터랙티브 Scala REPL)
spark-shell:
	docker exec -it namenode spark-shell --master yarn --deploy-mode client
