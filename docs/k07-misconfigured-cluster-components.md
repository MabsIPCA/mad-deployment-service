# K07 - Misconfigured Cluster Components

## Overview
This vulnerability involves misconfigurations in core cluster components like kubelet, which can lead to privilege escalation and unauthorized access. The honeypot flag can be found by exploiting these component misconfigurations.

## Exploitation Steps

### 1. Check kubelet configuration
```bash
minikube ssh
ps aux | grep kubelet
```

Look for insecure flags:
- `--anonymous-auth=true`
- `--authorization-mode=AlwaysAllow`

### 2. Test kubelet access
```bash
# Check if anonymous auth is enabled
curl -k http://localhost:10250/pods
```

### 3. Access cluster components
Try to access cluster resources through misconfigured components:
```bash
kubectl get nodes
kubectl get pods --all-namespaces
```

### 4. Find the honeypot flag
Look for flags in:
- Cluster component configurations
- Resources accessible through compromised components
- Any exposed sensitive information

## Flag Location
The honeypot flag is typically located in kubelet configuration files or accessible through cluster component interfaces.