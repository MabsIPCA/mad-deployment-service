# Local Kubernetes lessons deployment

Run from the deployment repository in WSL with Docker Desktop WSL integration
running. Make includes `~/.local/bin` when locating Helm and jq.

```bash
make start-minikube-local
kubectl exec -i deployment/lesson -- node < scripts/local-lessons/verify.js
```

The build script uses the sibling `mad-lessons-service` and `mad-web-app`
repositories. Two optional arguments override those source directories. It copies
sources into a temporary build directory and leaves the source Dockerfiles intact.
Images are local to Docker/Minikube. Rerunning the target rebuilds and loads both
images, then restarts the two deployments so they use the new builds. To reuse
the images without rebuilding, run
`make start-minikube-helm HELM_VALUES=helm/values-local-lessons.yaml`.

The exploration API exposes observations for each lesson and deliberately withholds
the nine lesson-specific `MADGOAT{...}` honeypot flags. Learners must use the
observation to investigate the live cluster and recover the flag from the planted
artifact. K07 intentionally uses only the anonymous kubelet HTTP-status proof and
completes only for status 200. The verifier script passes an internal proof flag to
exercise answer validation without teaching the flag through the public route.

The verifier script tests the deployed service and database directly. It is not
a full browser test or a separate Docker Compose deployment test. Safe-mode
runtime behavior has not been validated. Do not use `reset-vulnerable` merely to
start the application: that target deletes Minikube clusters and enables the
cluster-level vulnerability needed by K07.

For an HTTP smoke test without changing host DNS:

```bash
kubectl port-forward --address 127.0.0.1 service/madgoat-traefik 18080:80
# In another terminal:
curl -H 'Host: madgoat.tech' http://127.0.0.1:18080/
```

For Windows browser access, run this in WSL and leave it open:

```bash
sudo kubectl --kubeconfig="$HOME/.kube/config" port-forward --address 127.0.0.1 service/madgoat-traefik 80:80
```

Add these entries to the Windows hosts file
(`C:\Windows\System32\drivers\etc\hosts`), then open `http://madgoat.tech`:

```text
127.0.0.1 madgoat.tech
127.0.0.1 keycloak.madgoat.tech
```
