#!/usr/bin/env bash

set -euo pipefail

APP_PORT="${APP_PORT:-19100}"
FRONTEND_PORT="${FRONTEND_PORT:-18080}"

echo "Checking frontend"
curl --fail --silent "http://127.0.0.1:${FRONTEND_PORT}/" >/dev/null

echo "Checking backend docs"
curl --fail --silent "http://127.0.0.1:${APP_PORT}/docs" >/dev/null

echo "Checking backend status"
curl --fail --silent "http://127.0.0.1:${APP_PORT}/api/admin/get-backend-status" >/dev/null

echo "Smoke test passed"
