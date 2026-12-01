# K04 - Lack of Centralised Policy Enforcement

## Overview
This vulnerability involves the absence of centralized policy enforcement mechanisms like Pod Security Admission (PSA). The honeypot flag can be found by exploiting these policy enforcement failures through the API service.

## Exploitation Steps

### 1. Explore via API endpoint
```bash
# Using the existing exploration API endpoint
curl -X POST http://madgoat.tech/api/lesson/k04/explore \
  -H "Content-Type: application/json" \
  -d '{"action":"check-psa","target":"k04-weak-pod-security"}'
```

### 2. Check for Pod Security Admission using kubectl (alternative method)
```bash
kubectl get namespaces -o yaml | grep -A5 -B5 "pod-security"
```

### 3. Run existing exploit script to verify vulnerability
```bash
scripts/exploits/k04-weakKyverno.sh
```

## Honeypot Flag Location
The honeypot flag can be found in:
- The namespace configuration that lacks proper Pod Security Admission
- Or as part of the Kyverno policy that should enforce security but doesn't

## API Integration
The exploration service provides an endpoint for this lesson:
- **Endpoint**: `POST /api/lesson/k04/explore`
- **Action**: `"check-psa"`
- **Target**: `"k04-weak-pod-security"`

To retrieve the flag, use the exploration API with the appropriate action and target parameters.

## Remediation
To remediate this vulnerability, implement proper policy enforcement by:
1. Enabling Pod Security Admission (PSA) with appropriate restrictions
2. Implementing admission controllers like Kyverno or OPA Gatekeeper
3. Creating namespace-level policies to enforce security standards
4. Using network policy enforcement tools

## References
- [OWASP Kubernetes Top 10 2025 - K04](https://owasp.org/www-project-kubernetes-top-ten/)
- [CIS Kubernetes Benchmark v1.12 - 1.2.9](https://www.cisecurity.org/benchmark/kubernetes/)