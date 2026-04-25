#!/usr/bin/env bash

set -euo pipefail

ROOT="${ASKCOS_AIO_ROOT:-/opt/askcos}"

mkdir -p "${ROOT}/data/logs"
mkdir -p "${ROOT}/data/mongo"
mkdir -p "${ROOT}/data/redis"
mkdir -p "${ROOT}/data/rabbitmq"

if [ -f "${ROOT}/init/init-mongo.py" ]; then
  echo "Mongo initialization script present at ${ROOT}/init/init-mongo.py"
  echo "Initial seed execution is intentionally deferred until mongod is ready."
fi
