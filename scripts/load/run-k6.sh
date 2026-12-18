#!/usr/bin/env bash
# KubeTravianZ load test: k6 against the game, with HPA watching live.
#
# Usage:
#   scripts/load/run-k6.sh                      # default target http://host.docker.internal:8082
#   BASE_URL=http://15.236.48.4 scripts/load/run-k6.sh   # against AWS
#
# k6 runs in Docker (no local install needed).

set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"

MSYS_NO_PATHCONV=1 docker run --rm -i --network host \
  -v "$ROOT/scripts/load:/scripts" \
  -e BASE_URL="${BASE_URL:-http://host.docker.internal:8082}" \
  grafana/k6 run /scripts/scenario.js
