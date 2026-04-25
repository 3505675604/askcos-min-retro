#!/usr/bin/env bash

set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")"/../.. && pwd)"
SERVICES_DIR="${ROOT}/askcos-aio-min-retro/services"
PARENT_DIR="$(dirname "${ROOT}")"

sync_dir() {
  local src="$1"
  local dst="$2"
  if [ -d "${src}" ]; then
    mkdir -p "${dst}"
    rsync -a --delete "${src}/" "${dst}/"
    echo "Synced ${src} -> ${dst}"
  else
    echo "Skip missing source: ${src}" >&2
  fi
}

sync_dir "${PARENT_DIR}/askcos-vue-nginx" "${SERVICES_DIR}/askcos-vue-nginx"
sync_dir "${PARENT_DIR}/template_relevance" "${SERVICES_DIR}/template_relevance"
sync_dir "${PARENT_DIR}/fast_filter" "${SERVICES_DIR}/fast_filter"
sync_dir "${PARENT_DIR}/scscore" "${SERVICES_DIR}/scscore"
sync_dir "${PARENT_DIR}/expand_one" "${SERVICES_DIR}/expand_one"

if [ -d "/tmp/askcos-rxnmapper" ]; then
  sync_dir "/tmp/askcos-rxnmapper" "${SERVICES_DIR}/rxnmapper"
elif [ -d "${PARENT_DIR}/atom_map/rxnmapper" ] && [ -n "$(find "${PARENT_DIR}/atom_map/rxnmapper" -mindepth 1 -maxdepth 1 -print -quit)" ]; then
  sync_dir "${PARENT_DIR}/atom_map/rxnmapper" "${SERVICES_DIR}/rxnmapper"
else
  echo "rxnmapper source not found; clone it first" >&2
fi
