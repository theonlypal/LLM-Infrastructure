# LLM-Infrastructure

A Helm chart for serving LLMs with **vLLM** on **Kubernetes**, with **GPU**
scheduling and **Prometheus/Grafana monitoring** wired in from the start.

vLLM gives you an OpenAI-compatible endpoint and a high-throughput batching
engine; this repo is the deployment layer around it — resource requests that
land pods on GPU nodes, a persistent weight cache, autoscaling, and the
ServiceMonitor / PrometheusRule / dashboard needed to actually watch it in prod.

## Layout

```
charts/vllm-serving/      Helm chart
  templates/
    deployment.yaml       vLLM pod: GPU requests, shm, startup/liveness probes
    service.yaml          ClusterIP exposing the API + /metrics
    pvc.yaml              persistent HuggingFace weight cache
    secret.yaml           HF token (gated models)
    hpa.yaml              optional autoscaling
    ingress.yaml          optional external access
    servicemonitor.yaml   Prometheus Operator scrape config
    prometheusrule.yaml   alerts: down / queue backlog / KV-cache / latency
monitoring/
  grafana-dashboard.json  requests, KV-cache, throughput, latency percentiles
examples/
  values-gpu-prod.yaml    7B model, 1 GPU/pod, autoscaling, persistent cache
  values-cpu-dev.yaml      tiny model, no GPU — for kind/minikube wiring tests
scripts/                  deploy.sh, smoke-test.sh
```

## Quick start

Requires a Kubernetes cluster with GPU nodes (the [NVIDIA device
plugin](https://github.com/NVIDIA/k8s-device-plugin) installed) and, for
monitoring, a Prometheus Operator (e.g. kube-prometheus-stack).

```bash
# gated models need a token; it is stored in a Secret, never committed
export HF_TOKEN=hf_xxx
helm upgrade --install vllm charts/vllm-serving \
  --namespace llm-serving --create-namespace \
  -f examples/values-gpu-prod.yaml \
  --set hfToken=$HF_TOKEN --wait

# or:
HF_TOKEN=$HF_TOKEN ./scripts/deploy.sh
```

Call the API:

```bash
kubectl port-forward svc/vllm-vllm-serving 8000:8000 -n llm-serving
curl http://localhost:8000/v1/models
./scripts/smoke-test.sh        # hits /v1/models and /v1/completions
```

## GPU scheduling

The pod requests `nvidia.com/gpu: <gpu.count>`, sets a `nodeSelector` of
`nvidia.com/gpu.present: "true"`, and tolerates the `nvidia.com/gpu` taint, so
pods only land on GPU nodes. `model.tensorParallelSize` should be `<= gpu.count`
to shard a model across multiple GPUs in one pod. The dev profile sets
`gpu.count: 0`, which drops the GPU request entirely for CPU-only clusters.

## Monitoring

vLLM serves Prometheus metrics on `/metrics`. The chart adds a **ServiceMonitor**
(with `prometheus.io/scrape` pod annotations as an Operator-less fallback) and a
**PrometheusRule** alerting on endpoint-down, queue backlog, KV-cache saturation,
and p99 latency. Import [`monitoring/grafana-dashboard.json`](monitoring/grafana-dashboard.json)
into Grafana. See [monitoring/README.md](monitoring/README.md).

## Validate without a cluster

```bash
make lint          # helm lint, defaults + both profiles
make template      # render the prod profile
make template-dev  # render the CPU/dev profile
```

CI runs `helm lint`, renders both profiles, parses the manifests, and validates
the dashboard JSON on every push.

## License

MIT
