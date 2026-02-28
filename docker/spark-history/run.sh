#!/bin/bash
set -e

# ============================================================
# Spark History Server 시작 스크립트
# ============================================================
# HDFS의 이벤트 로그를 읽어 완료된 Spark Job의 상세 정보를
# 웹 UI로 제공합니다.
# Web UI: http://localhost:18080
#
# spark-defaults.conf에서 설정한 spark.history.fs.logDirectory를
# 참조하여 이벤트 로그를 읽습니다.
# ============================================================

# HDFS가 준비될 때까지 잠시 대기
sleep 10

echo "=== Spark History Server 시작 ==="

# 포그라운드로 직접 실행
exec spark-class org.apache.spark.deploy.history.HistoryServer
