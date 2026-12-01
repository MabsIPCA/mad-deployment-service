# K09 - Misconfigured Authentication Defaults

## Overview
This vulnerability involves misconfigured authentication defaults, including shared service accounts and default credentials. The honeypot flag can be found by exploiting these authentication misconfigurations through the API service.

## Exploitation Steps

### 1. Explore via API endpoint
```bash
# Using the existing exploration API endpoint
curl -X POST http://madgoat.tech/api/lesson/k09/explore \
  -H "Content-Type: application/json" \
  -d '{"action":"check-service-account","target":"default"}'
```

### 2. Check for shared service accounts using kubectl (alternative method)
```bash
kubectl get deployments -l io.mad.lesson -o yaml | grep -A5 -B5 "serviceAccount"
```

### 3. Run existing exploit script to verify vulnerability
```bash
scripts/exploits/k09-anonymousKeycloakBootstrap.sh
```

## Honeypot Flag Location
The honeypot flag can be found in:
- The shared service account configuration that allows unauthorized access
- Or as part of the default credentials that are exposed in the environment

## API Integration
The exploration service provides an endpoint for this lesson:
- **Endpoint**: `POST /api/lesson/k09/explore`
- **Action**: `"check-service-account"`
- **Target**: `"default"`

To retrieve the flag, use the exploration API with the appropriate action and target parameters.

## Remediation
To remediate this vulnerability, implement proper authentication by:
1. Creating dedicated service accounts for each application
2. Removing unnecessary permissions from default service accounts
3. Using RBAC to restrict access to sensitive resources
4. Implementing proper credential rotation policies

## References
- [OWASP Kubernetes Top 10 2025 - K09](https://owasp.org/www-project-kubernetes-top-ten/)
- [CIS Kubernetes Benchmark v1.12 - 5.4.2](https://www.cisecurity.org/benchmark/kubernetes/)