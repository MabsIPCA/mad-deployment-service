# K05 - Network Segmentation Failures

## Overview
This vulnerability involves inadequate network segmentation and overly permissive network policies. The honeypot flag can be found by exploiting these network misconfigurations through the API service.

## Exploitation Steps

### 1. Explore via API endpoint
```bash
# Using the existing exploration API endpoint
curl -X POST http://madgoat.tech/api/lesson/k05/explore \
  -H "Content-Type: application/json" \
  -d '{"action":"check-network-policy","target":"k05-noDefaultDeny"}'
```

### 2. Check for network policies using kubectl (alternative method)
```bash
kubectl get networkpolicies -A
```

### 3. Run existing exploit script to verify vulnerability
```bash
scripts/exploits/k05-noDefaultDeny.sh
```

## Honeypot Flag Location
The honeypot flag can be found in:
- The network policy configuration that allows unrestricted access
- Or as part of the service that is exposed without proper network restrictions

## API Integration
The exploration service provides an endpoint for this lesson:
- **Endpoint**: `POST /api/lesson/k05/explore`
- **Action**: `"check-network-policy"`
- **Target**: `"k05-noDefaultDeny"`

To retrieve the flag, use the exploration API with the appropriate action and target parameters.

## Remediation
To remediate this vulnerability, implement proper network segmentation by:
1. Creating default-deny NetworkPolicies for all namespaces
2. Implementing granular ingress/egress rules
3. Using network policy enforcement tools like Calico or Cilium
4. Restricting access to sensitive services

## References
- [OWASP Kubernetes Top 10 2025 - K05](https://owasp.org/www-project-kubernetes-top-ten/)
- [CIS Kubernetes Benchmark v1.12 - 5.3.2](https://www.cisecurity.org/benchmark/kubernetes/)