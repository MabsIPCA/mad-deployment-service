# Local Kubernetes lessons deployment

Run from the deployment repository in WSL. Helm and jq are installed in
`~/.local/bin`; include it in PATH. Docker Desktop WSL integration must be running.

```bash
export PATH="$HOME/.local/bin:$PATH"
bash scripts/local-lessons/build.sh
make start-minikube-helm HELM_VALUES=helm/values-local-lessons.yaml
kubectl exec -i deployment/lesson -- node < scripts/local-lessons/verify.js
```

The build script uses the sibling `mad-lessons-service` and `mad-web-app`
repositories. Two optional arguments override those source directories. It copies
sources into a temporary build directory and leaves the source Dockerfiles intact.
Images are local to Docker/Minikube; nothing is pushed to a registry. Use the
Helm override on subsequent deployments to retain the local images.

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

The browser build uses `http://madgoat.tech` and `http://keycloak.madgoat.tech`
on port 80. Browser access still needs those names mapped to a reachable ingress
address and forwarding/tunneling to port 80 on the Windows/WSL host. Opening
localhost:18080 alone does not satisfy the host-based routes or login URLs.
