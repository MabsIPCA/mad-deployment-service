# K08 - Supply Chain Vulnerabilities

## Overview
This vulnerability involves supply chain issues that can be exploited through the metadata service simulation. The honeypot flag can be found by exploiting these supply chain misconfigurations through the API service.

## Exploitation Steps

### 1. Explore via API endpoint
```bash
# Using the existing exploration API endpoint
curl -X POST http://madgoat.tech/api/lesson/k08/explore \
  -H "Content-Type: application/json" \
  -d '{"action":"request-metadata","target":"k08-metadata"}'
```

### 2. Check metadata service using kubectl (alternative method)
```bash
kubectl get pods -l app.kubernetes.io/name=metadata-simulator
```

### 3. Run existing exploit script to verify vulnerability
```bash
scripts/exploits/k08-cluster-to-cloud-conceptual.sh
```

## Honeypot Flag Location
The honeypot flag can be found in:
- The metadata simulator service configuration
- Or as part of the simulated cloud metadata that is exposed

## API Integration
The exploration service provides an endpoint for this lesson:
- **Endpoint**: `POST /api/lesson/k08/explore`
- **Action**: `"request-metadata"`
- **Target**: `"k08-metadata"`

To retrieve the flag, use the exploration API with the appropriate action and target parameters.

## Remediation
To remediate this vulnerability, implement supply chain security by:
1. Using trusted base images from verified sources
2. Implementing image signing and verification
3. Scanning container images for vulnerabilities
4. Implementing proper supply chain governance

## References
- [OWASP Kubernetes Top 10 2025 - K08](https://owasp.org/www-project-kubernetes-top-ten/)
- [CIS Kubernetes Benchmark v1.12 - 5.3.1](https://www.cisecurity.org/benchmark/kubernetes/)