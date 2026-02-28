#!/bin/bash
set -e

# ============================================================
# Worker 시작 스크립트 (DataNode + NodeManager)
# ============================================================
# 프로덕션 환경과 동일하게 DataNode과 NodeManager를 같은
# 머신(컨테이너)에서 실행합니다.
#
# 이렇게 하는 이유:
#   YARN은 데이터가 있는 노드에 작업을 배치합니다 (데이터 지역성).
#   DataNode과 NodeManager가 같은 머신에 있어야 이 최적화가 동작합니다.
#
# DataNode → 백그라운드 실행
# NodeManager → 포그라운드 실행 (컨테이너 생명주기와 연결)
# ============================================================

echo "=== DataNode 시작 (백그라운드) ==="
hdfs datanode &

echo "=== NodeManager 시작 ==="
yarn nodemanager
