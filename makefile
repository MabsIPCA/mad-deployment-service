
# WSL 2 with Docker Desktop. Override these when the WSL VM has more resources.
export PATH := $(HOME)/.local/bin:$(PATH)
MINIKUBE_DRIVER ?= docker
MINIKUBE_CPUS ?= 4
MINIKUBE_MEMORY ?= 10000MB
HELM_VALUES ?=
HELM_VALUE_ARGS = $(if $(HELM_VALUES),-f "$(HELM_VALUES)")
MINIKUBE_EXTRA_CONFIG ?=
MINIKUBE_START_ARGS = --driver=$(MINIKUBE_DRIVER) --cpus=$(MINIKUBE_CPUS) --memory=$(MINIKUBE_MEMORY) $(MINIKUBE_EXTRA_CONFIG)

.PHONY: minikube-ready
minikube-ready:
	@command -v minikube >/dev/null || { echo "Install Minikube in WSL first: https://minikube.sigs.k8s.io/docs/start/"; exit 1; }
	@docker info >/dev/null || { echo "Start Docker Desktop and enable WSL integration for this distro."; exit 1; }
	minikube start $(MINIKUBE_START_ARGS)
	kubectl wait --for=condition=Ready node/minikube --timeout=180s

.PHONY: minikube-network
minikube-network: minikube-ready
	minikube addons enable ingress
	minikube addons enable ingress-dns
	@command -v jq >/dev/null || { echo "Install jq in WSL to configure Mad Goat DNS."; exit 1; }
	@MINIKUBE_IP=$$(minikube ip); \
	  kubectl get configmap coredns -n kube-system -o json | \
	  jq --arg ip "$$MINIKUBE_IP" '.data.Corefile |= (if contains("madgoat.tech:53") then . else . + "\nmadgoat.tech:53 {\n    errors\n    cache 30\n    forward . " + $$ip + "\n}\n" end)' | \
	  kubectl apply -f -
	kubectl rollout restart deployment coredns -n kube-system
	kubectl rollout status deployment coredns -n kube-system --timeout=180s

.PHONY: start-minikube-k8s
start-minikube-k8s: minikube-network
	bash k8s/install.sh

.PHONY: helm-dependencies
helm-dependencies:
	helm repo add traefik https://traefik.github.io/charts --force-update
	helm dependency build ./helm/charts/madgoat-infra
	helm dependency build ./helm/charts/madgoat

.PHONY: start-minikube-helm
start-minikube-helm: minikube-network helm-dependencies
	helm upgrade --install madgoat ./helm/charts/madgoat $(HELM_VALUE_ARGS)

.PHONY: start-minikube-local
start-minikube-local: minikube-network helm-dependencies
	bash scripts/local-lessons/build.sh
	helm upgrade --install madgoat ./helm/charts/madgoat -f helm/values-local-lessons.yaml $(HELM_VALUE_ARGS)
	kubectl rollout restart deployment/lesson deployment/webapp
	kubectl rollout status deployment/lesson --timeout=180s
	kubectl rollout status deployment/webapp --timeout=180s

# ---------------------------------------------------------------------------
# Vulnerability benchmark targets
# ---------------------------------------------------------------------------

# All vulnerability flags — default=true (vulnerable benchmark mode)
VULN_FLAGS := \
  --set global.vulnerabilities.k01_runAsRoot=true \
  --set global.vulnerabilities.k01_readOnlyRootFs=true \
  --set global.vulnerabilities.k01_privileged=true \
  --set global.vulnerabilities.k01_unboundedResources=true \
  --set global.vulnerabilities.k02_clusterAdminBinding=true \
  --set global.vulnerabilities.k02_secretsListWatch=true \
  --set global.vulnerabilities.k03_plaintextConfigMapSecrets=true \
  --set global.vulnerabilities.k03_jwtKeyInEnv=true \
  --set global.vulnerabilities.k05_noDefaultDeny=true \
  --set global.vulnerabilities.k05_permissiveNetpol=true \
  --set global.vulnerabilities.k05_noEgressControls=true \
  --set global.vulnerabilities.k06_traefikDashboardExposed=true \
  --set global.vulnerabilities.k06_rabbitmqMgmtExposed=true \
  --set global.vulnerabilities.k08_metadataReachable=true \
  --set global.vulnerabilities.k09_anonymousKeycloakBootstrap=true \
  --set global.vulnerabilities.k09_sharedServiceAccount=true

SAFE_FLAGS := \
  --set global.vulnerabilities.k01_runAsRoot=false \
  --set global.vulnerabilities.k01_readOnlyRootFs=false \
  --set global.vulnerabilities.k01_privileged=false \
  --set global.vulnerabilities.k01_unboundedResources=false \
  --set global.vulnerabilities.k02_clusterAdminBinding=false \
  --set global.vulnerabilities.k02_secretsListWatch=false \
  --set global.vulnerabilities.k03_plaintextConfigMapSecrets=false \
  --set global.vulnerabilities.k03_jwtKeyInEnv=false \
  --set global.vulnerabilities.k05_noDefaultDeny=false \
  --set global.vulnerabilities.k05_permissiveNetpol=false \
  --set global.vulnerabilities.k05_noEgressControls=false \
  --set global.vulnerabilities.k06_traefikDashboardExposed=false \
  --set global.vulnerabilities.k06_rabbitmqMgmtExposed=false \
  --set global.vulnerabilities.k08_metadataReachable=false \
  --set global.vulnerabilities.k09_anonymousKeycloakBootstrap=false \
  --set global.vulnerabilities.k09_sharedServiceAccount=false

.PHONY: deploy-vulnerable
deploy-vulnerable: helm-dependencies
	helm upgrade --install madgoat ./helm/charts/madgoat $(HELM_VALUE_ARGS) $(VULN_FLAGS)

.PHONY: deploy-safe
deploy-safe: helm-dependencies
	helm upgrade --install madgoat ./helm/charts/madgoat $(HELM_VALUE_ARGS) $(SAFE_FLAGS)
	kubectl delete clusterpolicy mad-goat-allow-all --ignore-not-found
	kubectl label namespace default pod-security.kubernetes.io/enforce=baseline pod-security.kubernetes.io/audit=restricted pod-security.kubernetes.io/warn=restricted --overwrite

.PHONY: reset-vulnerable
reset-vulnerable:
	minikube delete --all 2>/dev/null || true
	$(MAKE) minikube-network MINIKUBE_EXTRA_CONFIG="--extra-config=kubelet.anonymous-auth=true --extra-config=kubelet.authorization-mode=AlwaysAllow"
	kubectl apply -f https://github.com/kyverno/kyverno/releases/download/v1.12.0/install.yaml
	kubectl wait --for=condition=ready pod -l app.kubernetes.io/name=kyverno -n kyverno --timeout=120s
	$(MAKE) deploy-vulnerable
	kubectl apply -k k8s/insecure-defaults/

.PHONY: reset-safe
reset-safe:
	minikube delete --all 2>/dev/null || true
	$(MAKE) minikube-network
	$(MAKE) deploy-safe

.PHONY: verify-exploit-%
verify-exploit-%:
	@bash scripts/exploits/$*.sh

.PHONY: gen-thesis-tables
gen-thesis-tables:
	bash thesis/kubernetes-vulns/scripts/gen-tables.sh

# ---------------------------------------------------------------------------

.PHONY: build-and-push-file-copy-images
build-and-push-file-copy-images:
	docker build -t ghcr.io/mad-goat-project/db-lesson:data -f k8s/db/image/dockerfile . --build-arg SRC_PATH=./compose/data/db-lesson-service --build-arg ENTRYPOINT_PATH=./k8s/db/image
	docker build -t ghcr.io/mad-goat-project/minio:data -f k8s/db/image/dockerfile . --build-arg SRC_PATH=./compose/data/minio-data --build-arg ENTRYPOINT_PATH=./k8s/db/image
	docker build -t ghcr.io/mad-goat-project/mc-minio:mc-minio -f k8s/infra/minio/image/Dockerfile .
	docker push ghcr.io/mad-goat-project/db-lesson:data
	docker push ghcr.io/mad-goat-project/minio:data
	docker push ghcr.io/mad-goat-project/mc-minio:mc-minio
