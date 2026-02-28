#!/bin/bash
# ============================================================
# YARN CLIENT 모드로 Spark Job 제출
# ============================================================
# Client 모드: Driver가 spark-submit을 실행한 컨테이너에서 동작.
#   → 터미널에서 stdout/stderr을 직접 볼 수 있음
#   → 실행 중 http://localhost:4040 에서 Spark UI 확인 가능
#   → 개발/디버깅 시 사용
#
# 사용법:
#   ./scripts/submit-yarn-client.sh [JAR경로] [메인클래스] [인자들...]
# ============================================================

JAR_PATH=${1:-/apps/wordcount/target/scala-2.12/spark-wordcount-1.0.0.jar}
MAIN_CLASS=${2:-com.sparkstudy.WordCount}
INPUT=${3:-hdfs://namenode:9000/user/root/input/sample.txt}
OUTPUT=${4:-hdfs://namenode:9000/user/root/output/wordcount-client-$(date +%s)}

echo "=== Submitting in YARN CLIENT mode ==="
echo "JAR:    $JAR_PATH"
echo "Class:  $MAIN_CLASS"
echo "Input:  $INPUT"
echo "Output: $OUTPUT"
echo ""

docker exec -it namenode spark-submit \
  --class "$MAIN_CLASS" \
  --master yarn \
  --deploy-mode client \
  --driver-memory 1g \
  --executor-memory 1g \
  --executor-cores 1 \
  --num-executors 2 \
  "$JAR_PATH" \
  "$INPUT" "$OUTPUT"
