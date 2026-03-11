#!/usr/bin/env bash
set -e

# DB 준비 대기 후 애플리케이션 기동

wait_for_postgres() {
  local databaseHost="$1"
  local databasePort="$2"
  local attemptCount=0
  local maxAttemptCount=30

  while true; do
    if (echo >/dev/tcp/"${databaseHost}"/"${databasePort}") >/dev/null 2>&1; then
      echo "준비됨: PostgreSQL"
      return 0
    fi
    attemptCount=$((attemptCount + 1))
    if [ "${attemptCount}" -ge "${maxAttemptCount}" ]; then
      echo "대기 시간 초과: PostgreSQL" >&2
      return 1
    fi
    echo "대기 중: PostgreSQL (${attemptCount}/${maxAttemptCount})"
    sleep 2
  done
}

if [ -n "${DB_HOST:-}" ]; then
  wait_for_postgres "${DB_HOST}" "${DB_PORT:-5432}"
fi

echo "PolyON-BPMN(Operaton)을 기동합니다..."
exec java ${JAVA_OPTS:-} -jar /app/app.jar

