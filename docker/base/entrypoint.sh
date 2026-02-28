#!/bin/bash
set -e

# ============================================================
# 공유 Entrypoint: 서비스 의존성 대기
# ============================================================
# SERVICE_PRECONDITION 환경변수에 "host:port" 쌍을 지정하면
# 해당 서비스가 준비될 때까지 대기한 후 CMD를 실행합니다.
#
# 예: SERVICE_PRECONDITION="namenode:9870 resourcemanager:8088"
# ============================================================

if [ -n "$SERVICE_PRECONDITION" ]; then
  for precondition in $SERVICE_PRECONDITION; do
    host=$(echo "$precondition" | cut -d: -f1)
    port=$(echo "$precondition" | cut -d: -f2)
    echo "Waiting for ${host}:${port} ..."
    while ! nc -z "$host" "$port" 2>/dev/null; do
      sleep 2
    done
    echo "${host}:${port} is available."
  done
fi

# CMD로 전달된 역할별 run.sh 실행
exec "$@"
