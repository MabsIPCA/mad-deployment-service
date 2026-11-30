# K04 - Lack of Centralised Policy Enforcement

## Overview
This vulnerability involves the absence of centralized policy enforcement mechanisms like Pod Security Admission (PSA) or Kyverno policies. The honeypot flag can be found by exploiting the lack of these controls.

## Exploitation Steps

### 1. Check for Pod Security Admission
```bash
kubectl get namespaces
kubectl describe namespace <namespace-name>
```

Look for:
- `pod-security.kubernetes.io/enforce` labels
- `pod-security.kubernetes.io/audit` labels
- `pod-security.kubernetes.io/warn` labels

### 2. Check for Kyverno policies
```bash
kubectl get clusterpolicies --all-namespaces
kubectl get policies --all-namespaces
```

### 3. Deploy a privileged container to test the lack of enforcement
```bash
kubectl run test-container --image=nginx --privileged=true -n default
```

If this succeeds, the cluster lacks proper policy enforcement.

### 4. Find the honeypot flag
Look for flags in:
- Privileged containers that were allowed to run
- Resources created without proper policy validation

## Flag Location
The honeypot flag is typically located in a privileged container or in resources that should have been blocked by policies but weren't.