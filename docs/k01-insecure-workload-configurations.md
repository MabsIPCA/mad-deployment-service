# K01 - Insecure Workload Configurations

## Overview
This vulnerability involves insecure workload configurations including privileged containers, unsafe resource limits, and improper filesystem permissions. The honeypot flag can be found by exploiting these insecure workload configurations through the API service.

## Exploitation Steps

### 1. Explore via API endpoint
```bash
# Using the existing exploration API endpoint
curl -X POST http://madgoat.tech/api/lesson/k01/explore \
  -H "Content-Type: application/json" \
  -d '{"action":"check-workload","target":"k01-privileged"}'
```

### 2. Check for privileged containers using kubectl (alternative method)
```bash
kubectl get pods -l io.mad.lesson | grep -i privileged
```

### 3. Run existing exploit script to verify vulnerability
```bash
scripts/exploits/k01-privileged.sh
```

## Honeypot Flag Location
The honeypot flag can be found in:
- The privileged container configuration that allows unauthorized access
- Or as part of the workload definition that has unsafe resource limits

## API Integration
The exploration service provides an endpoint for this lesson:
- **Endpoint**: `POST /api/lesson/k01/explore`
- **Action**: `"check-workload"`
- **Target**: `"k01-privileged"`

To retrieve the flag, use the exploration API with the appropriate action and target parameters.

## Remediation
To remediate this vulnerability, implement proper workload security by:
1. Removing privileged containers where possible
2. Setting appropriate resource limits and requests
3. Using read-only root filesystems
4. Implementing proper security contexts

## References
- [OWASP Kubernetes Top 10 2025 - K01](https://owasp.org/www-project-kubernetes-top-ten/)
- [CIS Kubernetes Benchmark v1.12 - 1.2.2](https://www.cisecurity.org/benchmark/kubernetes/)