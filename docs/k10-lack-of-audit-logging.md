# K10 - Lack of Audit Logging

## Overview
This vulnerability involves inadequate audit logging configuration that prevents tracking of security-relevant events. The honeypot flag can be found by exploiting this logging misconfiguration through the API service.

## Exploitation Steps

### 1. Explore via API endpoint
```bash
# Using the existing exploration API endpoint
curl -X POST http://madgoat.tech/api/lesson/k10/explore \
  -H "Content-Type: application/json" \
  -d '{"action":"check-audit-policy"}'
```

### 2. Check audit policy configuration using kubectl (alternative method)
```bash
kubectl get configmaps -n kube-system | grep audit
```

### 3. Run existing exploit script to verify vulnerability
```bash
scripts/exploits/k10-noAuditPolicy.sh
```

## Honeypot Flag Location
The honeypot flag can be found in:
- The apiserver configuration that lacks proper audit policy
- Or as part of the audit log files that should have been generated but weren't

## API Integration
The exploration service provides an endpoint for this lesson:
- **Endpoint**: `POST /api/lesson/k10/explore`
- **Action**: `"check-audit-policy"`

To retrieve the flag, use the exploration API with the appropriate action. Note that for K10, this returns information about audit configuration rather than a secret.

## Remediation
To remediate this vulnerability, implement proper audit logging by:
1. Configuring audit policies for the API server
2. Setting up appropriate audit log destinations
3. Implementing log rotation and retention policies
4. Monitoring audit logs for security-relevant events

## References
- [OWASP Kubernetes Top 10 2025 - K10](https://owasp.org/www-project-kubernetes-top-ten/)
- [CIS Kubernetes Benchmark v1.12 - 1.2.16](https://www.cisecurity.org/benchmark/kubernetes/)