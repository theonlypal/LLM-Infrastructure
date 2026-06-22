# Monitoring

vLLM exposes Prometheus metrics on `/metrics` (same port as the API). This chart
ships two pieces of the monitoring stack:

- **ServiceMonitor** (`templates/servicemonitor.yaml`) — tells a Prometheus
  Operator install to scrape the service every 15s. For clusters without the
  Operator, the pod also carries `prometheus.io/scrape` annotations as a
  fallback.
- **PrometheusRule** (`templates/prometheusrule.yaml`) — alerts on endpoint
  down, queue backlog, KV-cache saturation, and p99 latency.

## Dashboard

Import [`grafana-dashboard.json`](grafana-dashboard.json) into Grafana
(Dashboards -> New -> Import). It tracks running/queued requests, GPU KV-cache
utilization, token throughput, and end-to-end latency percentiles.

## Key vLLM metrics

| metric | meaning |
|---|---|
| `vllm:num_requests_running` | requests currently decoding |
| `vllm:num_requests_waiting` | requests queued (scale-out signal) |
| `vllm:gpu_cache_usage_perc` | KV-cache utilization (0–1) |
| `vllm:generation_tokens_total` | output tokens (rate = tok/s) |
| `vllm:e2e_request_latency_seconds_bucket` | latency histogram |

## Prerequisites

- kube-prometheus-stack (or any Prometheus Operator) for ServiceMonitor /
  PrometheusRule CRDs.
- For GPU-level metrics (utilization, memory, temperature), install NVIDIA DCGM
  Exporter on the GPU nodes — it complements vLLM's application metrics.
