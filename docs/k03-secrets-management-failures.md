# K03 - Secrets Management Failures

## Overview
This vulnerability involves insecure handling of secrets and credentials, including plaintext storage in ConfigMaps. The honeypot flag can be found by exploiting these secrets management failures through the API service.

## Exploitation Steps

### 1. Explore via API endpoint
```bash
# Using the existing exploration API endpoint
curl -X POST http://madgoat.tech/api/lesson/k03/explore \
  -H "Content-Type: application/json" \
  -d '{"action":"read-config-map","target":"env-lesson"}'
```

### 2. Check for plaintext secrets using kubectl (alternative method)
```bash
kubectl get configmaps -l io.mad.lesson
```

### 3. Run existing exploit script to verify vulnerability
```bash
scripts/exploits/k03-secrets-management-failures.sh
```

## Honeypot Flag Location
The honeypot flag can be found in:
- The ConfigMap that contains plaintext secrets
- Or as part of the environment variables exposed without proper encryption

## API Integration
The exploration service provides an endpoint for this lesson:
- **Endpoint**: `POST /api/lesson/k03/explore`
- **Action**: `"read-config-map"`
- **Target**: `"env-lesson"`

To retrieve the flag, use the exploration API with the appropriate action and target parameters.

## Remediation
To remediate this vulnerability, implement proper secrets management by:
1. Using Kubernetes Secrets instead of ConfigMaps for sensitive data
2. Implementing secret encryption at rest
3. Using tools like SealedSecrets or HashiCorp Vault
4. Restricting access to secrets using RBAC

## References
- [OWASP Kubernetes Top 10 2025 - K03](https://owasp.org/www-project-kubernetes-top-ten/)
- [CIS Kubernetes Benchmark v1.12 - 5.4.2](https://www.cisecurity.org/benchmark/kubernetes/)