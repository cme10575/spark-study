#!/bin/bash
set -e

# ============================================================
# NameNode 시작 스크립트
# ============================================================
# 1. 최초 실행 시 HDFS를 포맷합니다
# 2. NameNode가 시작된 후 필요한 HDFS 디렉토리를 생성합니다
# 3. NameNode를 포그라운드로 실행합니다
# ============================================================

NAMEDIR="/hadoop/dfs/name"

# 최초 실행: HDFS 포맷 (이미 포맷되었으면 건너뜀)
if [ ! -d "$NAMEDIR/current" ]; then
  echo "=== NameNode 최초 실행: HDFS 포맷 중... ==="
  hdfs namenode -format -force -nonInteractive
fi

# NameNode 시작 후 HDFS 디렉토리 생성 (백그라운드)
(
  # NameNode가 완전히 시작될 때까지 대기
  sleep 20

  echo "=== HDFS 디렉토리 생성 중... ==="
  hdfs dfs -mkdir -p /spark-history
  hdfs dfs -mkdir -p /spark-logs
  hdfs dfs -mkdir -p /app-logs
  hdfs dfs -mkdir -p /user/root/input
  hdfs dfs -mkdir -p /user/root/output

  hdfs dfs -chmod 777 /spark-history
  hdfs dfs -chmod 777 /spark-logs
  hdfs dfs -chmod 777 /app-logs

  echo "=== HDFS 디렉토리 생성 완료 ==="
) &

# NameNode를 포그라운드로 실행 (컨테이너 생명주기와 연결)
echo "=== NameNode 시작 ==="
hdfs namenode
