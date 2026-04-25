#!/usr/bin/env bash

set -euo pipefail

ROOT="${ASKCOS_AIO_ROOT:-/opt/askcos}"
ENV_FILE="${ROOT}/config/.env"

if [ -f "${ENV_FILE}" ]; then
  set -a
  # shellcheck disable=SC1090
  source "${ENV_FILE}"
  set +a
fi

mkdir -p "${ROOT}/data/mongo"
mkdir -p "${ROOT}/data/redis"
mkdir -p "${ROOT}/data/rabbitmq"
mkdir -p "${ROOT}/data/logs"
mkdir -p "${ROOT}/run"

if [ -x "${ROOT}/init/init-data.sh" ]; then
  "${ROOT}/init/init-data.sh"
fi

exec /usr/bin/supervisord -c "${ROOT}/config/supervisord.conf"
