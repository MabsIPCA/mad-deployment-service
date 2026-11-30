# K10 - Lack of Audit Logging

## Overview
This vulnerability involves the absence of proper audit logging in the Kubernetes API server, making it difficult to detect and investigate security incidents. The honeypot flag can be found by exploiting this lack of monitoring.

## Exploitation Steps

### 1. Check for audit policy configuration
```bash
minikube ssh
ps aux | grep kube-apiserver | grep audit-policy-file
```

### 2. Verify if audit logging is enabled
```bash
kubectl get apiservices
kubectl get events --all-namespaces
```

### 3. Test API server access
Try to perform actions that should be logged:
```bash
kubectl get pods --all-namespaces
kubectl get secrets --all-namespaces
```

### 4. Look for audit logs (if available)
```bash
# If you have access to the node
minikube ssh
sudo journalctl -u kubelet | grep audit
```

### 5. Find the honeypot flag
Look for flags in:
- Any accessible audit log files
- Resources that should have been audited but weren't
- Configuration files that disable auditing

## Flag Location
The honeypot flag is typically located in API server configuration or audit log files that should have been present but aren't.