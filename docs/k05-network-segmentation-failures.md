# K05 - Inadequate Network Segmentation

## Overview
This vulnerability involves inadequate network segmentation that allows unauthorized communication between pods and services. The honeypot flag can be found by exploiting these network misconfigurations.

## Exploitation Steps

### 1. Check current network policies
```bash
kubectl get networkpolicies --all-namespaces
kubectl describe networkpolicies --all-namespaces
```

### 2. Identify if there are default-deny policies
Look for policies that allow all traffic or have no restrictions.

### 3. Test connectivity between pods
```bash
kubectl get pods -l io.mad.service=lesson
kubectl exec <pod-name> -- ping <other-pod-ip>
```

### 4. Access internal services
Try to reach services that should be isolated:
```bash
kubectl get svc --all-namespaces
kubectl port-forward <service-name> <port>:<port>
```

### 5. Find the honeypot flag
Look for flags in:
- Direct pod-to-pod communication
- Services that should have been restricted
- Any accessible internal resources

## Flag Location
The honeypot flag is typically located in a service or pod that should have been isolated but wasn't due to missing network policies.