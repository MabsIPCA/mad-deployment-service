# Kubernetes Lessons Handover

## Current state

The Kubernetes lesson flow uses an authenticated exploration API and CTF-style honeypots. Lessons K01-K06 and K08-K10 require the learner to exploit or prove the corresponding live cluster weakness, recover the flag from its planted Kubernetes artifact, and submit it through assessment validation. The public exploration API returns observations only and never discloses the flag. K07 deliberately has no flag and completes only when the anonymous kubelet probe returns HTTP 200.

The work spans this repository and the sibling `../mad-lessons-service` and `../mad-web-app` repositories. The working trees already contain other uncommitted changes; do not discard or reset them.

## Exploration API

Authenticated users with the `app-user` realm role call:

```text
POST /kubernetes-lessons/labs/:code/explore
Content-Type: application/json
```

Only the following lesson-specific actions and targets are accepted. This is intentionally not a general Kubernetes API proxy.

| Lesson | Request body | Cluster evidence | Result |
| --- | --- | --- | --- |
| K01 | `{"action":"inspect-workload","target":"mad4shell-unsafe"}` | Privileged workload and Deployment annotation | Observation only. Recover the annotation after proving the foothold. |
| K02 | `{"action":"read-secret","target":"mad-k02-proof"}` | Workload identity can read the proof Secret | Observation only. Use the compromised identity to decode the Secret. |
| K03 | `{"action":"read-config-map","target":"env-lesson"}` | `DB_PASSWORD` exposed in ConfigMap | Observation only. Read the ConfigMap data to recover the flag. |
| K04 | `{"action":"dry-run-privileged-pod"}` | Admission accepts a privileged pod dry-run | Observation only. Read the canary after the accepted dry run. |
| K05 | `{"action":"probe-service","target":"mad-keycloak:8080"}` | Lesson pod can reach Keycloak | Observation only. Recover the reachable Service annotation. |
| K06 | `{"action":"inspect-ingress-route","target":"dashboard"}` | Dashboard IngressRoute exists | Observation only. Inspect the exposed route artifact. |
| K07 | `{"action":"probe-kubelet"}` | Anonymous kubelet `/pods` status | Status proof only; must be `200` |
| K08 | `{"action":"request-metadata","target":"mad-k08-metadata:8080"}` | Simulated metadata service is reachable | Observation only. Request the simulator from the workload. |
| K09 | `{"action":"inspect-workload-identities"}` | Lesson and profile share the default ServiceAccount | Observation only. Inspect the matching Deployment annotations. |
| K10 | `{"action":"inspect-api-server-audit"}` | API server has no audit-policy argument | Observation only. Read the audit canary after the proof. |

The normal assessment answer endpoint accepts the learner-recovered flag. It re-runs the live cluster check before awarding assessment and lesson progress. A copied flag is therefore not accepted when the vulnerable condition is absent. Flag matching is case-insensitive because submitted answers are normalized. The verifier has an internal flag-reveal mode used only by tests and answer validation. The authenticated exploration route never enables it.

## Important files

Deployment and planted artifacts:

- `helm/charts/madgoat/templates/deployment.yaml` - K01 and K09 flags.
- `helm/charts/madgoat/templates/configmap.yaml` - K03 flag.
- `helm/charts/madgoat/templates/lesson-flags.yaml` - K04 and K10 canaries.
- `helm/charts/madgoat/templates/k08-metadata.yaml` - K08 simulator flag.
- `helm/charts/madgoat-infra/templates/core-services.yaml` - K05 flag.
- `helm/charts/madgoat-infra/templates/dashboard.yaml` - K06 flag.
- `helm/charts/madgoat-infra/templates/secret.yaml` - K02 flag.
- `k8s/envs/k02-proof-secret.yaml` and `k8s/services/k08-metadata/metadata.yaml` - non-Helm equivalents.

Lesson service:

- `../mad-lessons-service/src/kubernetes-lessons/kubernetes-lessons.controller.ts` - exploration route.
- `../mad-lessons-service/src/kubernetes-lessons/kubernetes-lessons.service.ts` - allow-list, cluster checks, flag verification, and progress writes.
- `../mad-lessons-service/src/kubernetes-lessons/catalog.ts` - API instructions shown in each lesson.
- `../mad-lessons-service/src/kubernetes-lessons/dto/explore-kubernetes-lesson.dto.ts` - validated request body.
- `../mad-lessons-service/docs/kubernetes-lessons/README.md` and `K01.md` through `K10.md` - request bodies, honeypot recovery, and resolution procedures.

Web application:

- `../mad-web-app/src/api/lessons-api/kubernetes-lessons.api.ts` - the capabilities and exploration requests.
- `../mad-web-app/src/components/assessment-container/KubernetesExplore.tsx` - the Explore control and live observations in each challenge.
- `../mad-web-app/src/components/tabs/Tabs.tsx` - displays exploration only for interactive Kubernetes challenges.

Local tooling:

- `scripts/local-lessons/build.sh` builds the sibling lesson and web repositories into local Minikube images.
- `scripts/local-lessons/verify.js` exercises all exploration actions and answer validation without retaining progress writes.
- `scripts/local-lessons/README.md` contains the local deployment workflow.

## Build and deploy

From this repository in WSL, with Docker Desktop integration enabled:

```bash
export PATH="$HOME/.local/bin:$PATH"
bash scripts/local-lessons/build.sh
make start-minikube-helm HELM_VALUES=helm/values-local-lessons.yaml
kubectl exec -i deployment/lesson -- node < scripts/local-lessons/verify.js
```

Use `make reset-vulnerable` only when a disposable Minikube cluster is intended. It deletes existing Minikube clusters and enables the anonymous kubelet configuration required for K07.

## Verification already completed

- The lesson service passed TypeScript compilation using `tsc -p tsconfig.build.json`.
- A mocked internal verification check accepted all nine expected flags and the K07 `200` proof.
- The Helm chart passed `helm lint`.
- A vulnerable Helm render contained all nine planted flags.
- A safe render removed the vulnerability-conditional flags. The K02, K04, and K10 canary resources remain planted, but the API does not return their flags unless the relevant live weakness succeeds.
- `git diff --check` passed for the lesson-service changes.
- The updated lesson and web app images built and loaded into Minikube.
- Helm upgrade revision 2 completed, and the lesson and web app Deployments rolled out.
- The live verifier accepted all nine flags and K07's `200` proof, rejected incorrect proofs, blocked legacy progress writes, and rejected Compose submissions.
- K06 also rejected private, protected, and unrelated routes in a focused check.
- The web application served its production page from the updated container.

## Remaining validation

Complete a browser session with an `app-user` account to verify the Explore control, answer submission, and lesson navigation end to end. The public route should return observations without flags. A safe-mode cluster check is also pending; the vulnerable Minikube profile was intentionally left running.

## Reproducing this deployment on another PC

The supported setup is a disposable Minikube cluster running from WSL 2. Use a machine with Docker Desktop, WSL 2 integration, `kubectl`, Minikube, Helm 3, `jq`, Git, and Node-compatible Docker builds. Allocate at least 4 CPUs and 10 GB of Minikube memory. The first build also needs access to Docker Hub for the base images and the Traefik Helm repository.

Clone these fork branches as sibling directories so the default build script can find them:

```bash
git clone --branch feat/kubernetes-lessons https://github.com/MabsIPCA/mad-deployment-service.git
git clone --branch feat/kubernetes-lessons https://github.com/MabsIPCA/mad-lessons-service.git
git clone --branch feat/kubernetes-lessons https://github.com/MabsIPCA/mad-web-app.git
```

The resulting layout is:

```text
<workspace>/mad-deployment-service
<workspace>/mad-lessons-service
<workspace>/mad-web-app
```

The changing services are the lesson service and web application images. The Kubernetes deployment repository supplies their Helm release, the vulnerable artifacts, Keycloak, databases, Traefik, the metadata simulator, and the lesson verifier. The web application does not contain exploit logic. It shows an Explore control for each interactive Kubernetes challenge and must be rebuilt when the local image override is used so the browser points at the local deployment.

### Files to stage

Stage only the feature files below. The working trees contain unrelated changes and generated files, so do not use `git add .`.

In `mad-deployment-service`, stage the Kubernetes lesson chart and local tooling:

```bash
git add \
  handover.md \
  makefile \
  helm/values-local-lessons.yaml \
  helm/charts/madgoat/templates/configmap.yaml \
  helm/charts/madgoat/templates/deployment.yaml \
  helm/charts/madgoat/templates/k08-metadata.yaml \
  helm/charts/madgoat/templates/lesson-flags.yaml \
  helm/charts/madgoat-infra/templates/core-services.yaml \
  helm/charts/madgoat-infra/templates/dashboard.yaml \
  helm/charts/madgoat-infra/templates/mad-network-networkpolicy.yaml \
  helm/charts/madgoat-infra/templates/secret.yaml \
  k8s/envs/env-lesson-configmap.yaml \
  k8s/envs/k02-proof-secret.yaml \
  k8s/services/k08-metadata/metadata.yaml \
  scripts/local-lessons
```

In `mad-lessons-service`, stage the verifier, catalog, route, DTO, module, and walkthroughs:

```bash
git add \
  src/kubernetes-lessons/catalog.ts \
  src/kubernetes-lessons/kubernetes-lessons.controller.ts \
  src/kubernetes-lessons/kubernetes-lessons.module.ts \
  src/kubernetes-lessons/kubernetes-lessons.service.ts \
  src/kubernetes-lessons/dto \
  docs/kubernetes-lessons
```

Do not stage `.env`, `node_modules`, `dist`, Helm render output, Docker build output, or unrelated thesis files. The local image tags are `madgoat-lessons:k8s-local-v2` and `madgoat-webapp:k8s-local-v2`. They are local-only tags and should not be committed or pushed.

### Build the local images

From `mad-deployment-service`, run:

```bash
export PATH="$HOME/.local/bin:$PATH"
bash scripts/local-lessons/build.sh
```

The script copies the sibling source trees into temporary build directories, excludes `.env` files and dependency directories, builds both images, and loads them into the active Minikube profile. To use different source locations, pass them explicitly:

```bash
bash scripts/local-lessons/build.sh /path/to/mad-lessons-service /path/to/mad-web-app
```

### Start a fresh vulnerable lab

This command deletes all Minikube profiles. Use it only for a disposable lab:

```bash
make reset-vulnerable HELM_VALUES=helm/values-local-lessons.yaml
```

It starts Minikube with anonymous kubelet access for K07, enables ingress, installs Kyverno, deploys the vulnerable Helm values, and applies the K07/K10 cluster defaults. On Kubernetes versions where the Kyverno client-side manifest fails with an annotation-size error, apply it server-side and wait for the Kyverno deployments before continuing:

```bash
kubectl apply --server-side -f https://github.com/kyverno/kyverno/releases/download/v1.12.0/install.yaml
kubectl wait --for=condition=available deployment --all -n kyverno --timeout=180s
make deploy-vulnerable HELM_VALUES=helm/values-local-lessons.yaml
kubectl apply -k k8s/insecure-defaults/
```

If Minikube is already running and has the required kubelet configuration, use the non-destructive path:

```bash
make start-minikube-helm HELM_VALUES=helm/values-local-lessons.yaml
```

The local override selects the rebuilt lesson and web images. If the cluster reports `ImagePullBackOff` for either local image, run `minikube image load` for both tags and restart the affected Deployment.

### Wait for the stack and verify

Wait until the lesson, Keycloak, database, metadata, Traefik, profile, and web pods are ready. Keycloak can report ready before port 8080 accepts connections, so retry K05 after its startup completes.

```bash
kubectl get pods --all-namespaces
kubectl rollout status deployment/lesson --timeout=180s
kubectl exec -i deployment/lesson -- node < scripts/local-lessons/verify.js
```

The verifier must accept all nine honeypot proofs and the K07 `200` proof, reject an incorrect proof, reject legacy progress writes, and reject Compose-mode submissions. It uses an internal flag-reveal argument for validation. The public exploration endpoint still returns observations without flags.

### Browser access

The browser uses `http://madgoat.tech` and `http://keycloak.madgoat.tech`. For a local smoke test:

```bash
kubectl port-forward --address 127.0.0.1 service/madgoat-traefik 18080:80
curl -H 'Host: madgoat.tech' http://127.0.0.1:18080/
```

For full browser access, map both hostnames to a reachable ingress address on the new PC. Port-forwarding localhost alone does not satisfy the host-based routes or Keycloak redirect URLs.

### Runtime configuration and secrets

The Helm charts provide the lab configuration, seeded database credentials, Keycloak realm, planted honeypots, and simulator response. No production credentials should be copied to the new PC. Keep local `.env` files out of the image build context. For a real deployment, replace the chart's development credentials with external Secrets, rotate all seeded passwords, and use a private registry instead of local image tags.

### Deployment acceptance checklist

- The lesson service starts with `DEPLOYMENT_KIND=kubernetes`.
- `POST /kubernetes-lessons/labs/:code/explore` requires an authenticated `app-user` and returns observations without flags.
- K01–K06 and K08–K10 flags are recovered from their live artifacts only after the corresponding exploit path is demonstrated.
- K07 accepts only anonymous kubelet status `200`.
- Wrong flags do not create assessment or lesson progress.
- Safe mode removes vulnerability-conditional flags and rejects the exploit paths.
- Existing Kubernetes lesson records contain the current challenge and resolution text after lesson-service startup.
- The web app Explore control shows live observations without exposing a honeypot flag.
