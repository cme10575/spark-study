#!/bin/bash
# ============================================================
# YARN CLUSTER 모드로 Spark Job 제출
# ============================================================
# Cluster 모드: Driver가 YARN의 NodeManager 위에서 동작.
#   → 터미널에서 stdout을 직접 볼 수 없음
#   → YARN UI (http://localhost:8088)에서 애플리케이션 상태 확인
#   → Spark History Server (http://localhost:18080)에서 완료된 Job 확인
#   → 로그 확인: docker exec namenode yarn logs -applicationId <appId>
#   → 프로덕션 환경에서 사용하는 모드
#
# 사용법:
#   ./scripts/submit-yarn-cluster.sh [JAR경로] [메인클래스] [인자들...]
# ============================================================

JAR_PATH=${1:-/apps/wordcount/target/scala-2.12/spark-wordcount-1.0.0.jar}
MAIN_CLASS=${2:-com.sparkstudy.WordCount}
INPUT=${3:-hdfs://namenode:9000/user/root/input/sample.txt}
OUTPUT=${4:-hdfs://namenode:9000/user/root/output/wordcount-cluster-$(date +%s)}

echo "=== Submitting in YARN CLUSTER mode ==="
echo "JAR:    $JAR_PATH"
echo "Class:  $MAIN_CLASS"
echo "Input:  $INPUT"
echo "Output: $OUTPUT"
echo ""
echo "Driver가 YARN 위에서 실행됩니다."
echo "상태 확인: http://localhost:8088"
echo ""

docker exec -it namenode spark-submit \
  --class "$MAIN_CLASS" \
  --master yarn \
  --deploy-mode cluster \
  --driver-memory 1g \
  --executor-memory 1g \
  --executor-cores 1 \
  --num-executors 2 \
  "$JAR_PATH" \
  "$INPUT" "$OUTPUT"
