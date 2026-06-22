CHART := charts/vllm-serving
RELEASE ?= vllm
NAMESPACE ?= llm-serving

.PHONY: lint template template-dev install smoke clean

lint:
	helm lint $(CHART)
	helm lint $(CHART) -f examples/values-gpu-prod.yaml
	helm lint $(CHART) -f examples/values-cpu-dev.yaml

template:
	helm template $(RELEASE) $(CHART) -f examples/values-gpu-prod.yaml

template-dev:
	helm template $(RELEASE) $(CHART) -f examples/values-cpu-dev.yaml

install:
	HF_TOKEN=$(HF_TOKEN) ./scripts/deploy.sh $(RELEASE) $(NAMESPACE)

smoke:
	./scripts/smoke-test.sh $(RELEASE) $(NAMESPACE)

clean:
	helm uninstall $(RELEASE) -n $(NAMESPACE) || true
