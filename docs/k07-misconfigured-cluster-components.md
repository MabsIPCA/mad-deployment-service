# K07 - Misconfigured Cluster Components

## Overview
This vulnerability involves misconfigurations in cluster components like kubelet, which can allow unauthorized access to the cluster's internal state. The honeypot flag can be found by exploiting these cluster component misconfigurations through the API service.

## Exploitation Steps

### 1. Explore via API endpoint
```bash
# Using the existing exploration API endpoint
curl -X POST http://madgoat.tech/api/lesson/k07/explore \
  -H "Content-Type: application/json" \
  -d '{"action":"probe-kubelet"}'
```

### 2. Check kubelet configuration using kubectl (alternative method)
```bash
kubectl get nodes -o yaml | grep -A5 -B5 "anonymous"
```

### 3. Run existing exploit script to verify vulnerability
```bash
scripts/exploits/k07-kubeletAlwaysAllow.sh
```

## Honeypot Flag Location
The honeypot flag can be found in:
- The kubelet configuration that allows anonymous access
- Or as part of the cluster's API server configuration that exposes sensitive information

## API Integration
The exploration service provides an endpoint for this lesson:
- **Endpoint**: `POST /api/lesson/k07/explore`
- **Action**: `"probe-kubelet"`

To retrieve the flag, use the exploration API with the appropriate action. Note that for K07, this returns a specific status rather than a secret.

## Remediation
To remediate this vulnerability, secure cluster components by:
1. Disabling anonymous authentication on kubelet
2. Configuring proper authorization modes
3. Implementing mutual TLS for kubelet communication
4. Restricting access to kubelet endpoints

## References
- [OWASP Kubernetes Top 10 2025 - K07](https://owasp.org/www-project-kubernetes-top-ten/)
- [CIS Kubernetes Benchmark v1.12 - 1.2.1](https://www.cisecurity.org/benchmark/kubernetes/)