# K02 - Overly Permissive RBAC

## Overview
This vulnerability involves overly permissive Role-Based Access Control (RBAC) configurations that allow unauthorized access to Kubernetes resources. The honeypot flag can be found by exploiting these RBAC misconfigurations.

## Exploitation Steps

### 1. Check cluster-admin binding
Run the existing exploit script:
```bash
./scripts/exploits/k02-clusterAdminBinding.sh
```

If the script returns exit code 0, the default service account is bound to cluster-admin role.

### 2. List secrets in all namespaces
```bash
kubectl get secrets --all-namespaces
```

### 3. Access sensitive information
```bash
kubectl get secrets -n default
kubectl get secrets -n kube-system
```

### 4. Find the honeypot flag
Look for flags in:
- Secrets with names containing "flag"
- ConfigMaps that might contain flags
- Any sensitive data in the cluster

### 5. Check permissions of current context
```bash
kubectl auth can-i --list
```

## Flag Location
The honeypot flag is typically located in a secret named `flag-secret` or similar in the default namespace.