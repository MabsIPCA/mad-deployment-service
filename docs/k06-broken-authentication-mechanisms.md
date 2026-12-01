# K06 - Broken Authentication Mechanisms

## Overview
This vulnerability involves broken authentication mechanisms, including publicly exposed dashboards and management interfaces. The honeypot flag can be found by exploiting these authentication misconfigurations through the API service.

## Exploitation Steps

### 1. Explore via API endpoint
```bash
# Using the existing exploration API endpoint
curl -X POST http://madgoat.tech/api/lesson/k06/explore \
  -H "Content-Type: application/json" \
  -d '{"action":"probe-service","target":"mad-keycloak"}'
```

### 2. Check for exposed dashboards using kubectl (alternative method)
```bash
kubectl get ingress -A | grep -i dashboard
```

### 3. Run existing exploit script to verify vulnerability
```bash
scripts/exploits/k06-traefikDashboardExposed.sh
```

## Honeypot Flag Location
The honeypot flag can be found in:
- The exposed dashboard configuration that allows unauthorized access
- Or as part of the IngressRoute that exposes sensitive management interfaces

## API Integration
The exploration service provides an endpoint for this lesson:
- **Endpoint**: `POST /api/lesson/k06/explore`
- **Action**: `"probe-service"`
- **Target**: `"mad-keycloak"`

To retrieve the flag, use the exploration API with the appropriate action and target parameters.

## Remediation
To remediate this vulnerability, implement proper authentication by:
1. Securing public-facing dashboards with authentication
2. Implementing proper ingress controller configurations
3. Using RBAC to restrict access to management interfaces
4. Configuring appropriate TLS settings for all exposed services

## References
- [OWASP Kubernetes Top 10 2025 - K06](https://owasp.org/www-project-kubernetes-top-ten/)
- [CIS Kubernetes Benchmark v1.12 - 5.3.1](https://www.cisecurity.org/benchmark/kubernetes/)