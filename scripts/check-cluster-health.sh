#!/bin/bash
# ============================================================
# 클러스터 상태 확인 스크립트
# ============================================================

echo "=========================================="
echo "  Spark-on-YARN 클러스터 상태 확인"
echo "=========================================="

echo ""
echo "--- HDFS 상태 ---"
docker exec namenode hdfs dfsadmin -report 2>/dev/null | head -20
echo ""

echo "--- YARN 노드 목록 ---"
docker exec resourcemanager yarn node -list 2>/dev/null
echo ""

echo "--- 컨테이너 상태 ---"
docker compose ps 2>/dev/null
echo ""

echo "--- Web UI ---"
echo "  HDFS NameNode:    http://localhost:9870"
echo "  YARN RM:          http://localhost:8088"
echo "  Spark History:    http://localhost:18080"
echo "  Worker-1 NM:      http://localhost:8042"
echo "  Worker-2 NM:      http://localhost:8043"
echo "  Worker-3 NM:      http://localhost:8044"
echo ""
