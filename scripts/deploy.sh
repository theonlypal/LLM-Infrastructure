#!/usr/bin/env bash
# Install or upgrade the vllm-serving chart.
#
#   HF_TOKEN=hf_xxx ./scripts/deploy.sh [release] [namespace] [values-file]
#
set -euo pipefail

RELEASE="${1:-vllm}"
NAMESPACE="${2:-llm-serving}"
VALUES="${3:-examples/values-gpu-prod.yaml}"
CHART="charts/vllm-serving"

EXTRA=()
if [[ -n "${HF_TOKEN:-}" ]]; then
  EXTRA+=(--set "hfToken=${HF_TOKEN}")
fi

helm upgrade --install "${RELEASE}" "${CHART}" \
  --namespace "${NAMESPACE}" \
  --create-namespace \
  --values "${VALUES}" \
  "${EXTRA[@]}" \
  --wait --timeout 15m

kubectl rollout status "deployment/${RELEASE}-vllm-serving" -n "${NAMESPACE}"
