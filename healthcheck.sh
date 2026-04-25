#!/usr/bin/env bash

set -euo pipefail

APP_PORT="${APP_PORT:-19100}"
FRONTEND_PORT="${FRONTEND_PORT:-18080}"

curl --fail --silent "http://127.0.0.1:${APP_PORT}/api/admin/get-backend-status" >/dev/null
curl --fail --silent "http://127.0.0.1:${FRONTEND_PORT}/" >/dev/null
