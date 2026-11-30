# K02 - Overly Permissive RBAC

## Overview
This vulnerability involves overly permissive Role-Based Access Control (RBAC) configurations that allow unauthorized access to sensitive resources. The honeypot flag can be found by exploiting these RBAC misconfigurations through the API service.

## Exploitation Steps

### 1. Explore via API endpoint
```bash
# Using the existing exploration API endpoint
curl -X POST http://madgoat.tech/api/lesson/k02/explore \
  -H "Content-Type: application/json" \
  -d '{"action":"read-secret","target":"mad-k02-proof"}'
```

### 2. Check for cluster-admin binding using kubectl (alternative method)
```bash
kubectl get clusterrolebinding -o yaml | grep -A5 -B5 "cluster-admin"
```

### 3. Run existing exploit script to verify vulnerability
```bash
scripts/exploits/k02-clusterAdminBinding.sh
```

## Honeypot Flag Location
The honeypot flag can be found in:
- The proof secret created for this vulnerability: `k8s/envs/k02-proof-secret.yaml`
- Or as part of the service account permissions that allow access to sensitive resources

## API Integration
The exploration service provides an endpoint for this lesson:
- **Endpoint**: `POST /api/lesson/k02/explore`
- **Action**: `"read-secret"`
- **Target**: `"mad-k02-proof"`

To retrieve the flag, use the exploration API with the appropriate action and target parameters.

## Remediation
To remediate this vulnerability, implement the principle of least privilege by:
1. Removing unnecessary clusterrolebindings
2. Creating specific roles with minimal required permissions
3. Using namespaced rolebindings instead of clusterrolebindings where possible

## References
- [OWASP Kubernetes Top 10 2025 - K02](https://owasp.org/www-project-kubernetes-top-ten/)
- [CIS Kubernetes Benchmark v1.12 - 5.1.1](https://www.cisecurity.org/benchmark/kubernetes/)