#!/usr/bin/env bash
# Port-forward the service and hit the OpenAI-compatible API.
#
#   ./scripts/smoke-test.sh [release] [namespace] [port]
#
set -euo pipefail

RELEASE="${1:-vllm}"
NAMESPACE="${2:-llm-serving}"
PORT="${3:-8000}"
SVC="${RELEASE}-vllm-serving"

kubectl port-forward "svc/${SVC}" "${PORT}:${PORT}" -n "${NAMESPACE}" >/dev/null 2>&1 &
PF_PID=$!
trap 'kill "${PF_PID}" 2>/dev/null || true' EXIT
sleep 3

echo "== /v1/models =="
curl -fsS "http://localhost:${PORT}/v1/models"

echo
echo "== /v1/completions =="
curl -fsS "http://localhost:${PORT}/v1/completions" \
  -H "Content-Type: application/json" \
  -d '{"model":"'"$(curl -fsS "http://localhost:${PORT}/v1/models" | sed -n 's/.*"id":"\([^"]*\)".*/\1/p' | head -1)"'","prompt":"Hello","max_tokens":16}'
echo
