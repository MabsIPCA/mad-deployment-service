# K03 - Secrets Management Failures

## Overview
This vulnerability involves storing sensitive information in plaintext within ConfigMaps and Secrets, making them easily accessible to unauthorized users. The honeypot flag can be found by exploiting these misconfigurations.

## Exploitation Steps

### 1. Check for plaintext secrets
```bash
kubectl get secrets --all-namespaces
kubectl get configmaps --all-namespaces
```

### 2. Look for sensitive data in resources
```bash
kubectl get secret <secret-name> -n <namespace> -o yaml
kubectl get configmap <configmap-name> -n <namespace> -o yaml
```

### 3. Find the honeypot flag
Look for flags in:
- Secret data fields that contain "flag{"
- ConfigMap data with sensitive information
- Environment variables containing credentials

### 4. Decode base64 encoded values
Secrets are often base64 encoded:
```bash
echo "<base64-encoded-value>" | base64 --decode
```

## Flag Location
The honeypot flag is typically stored as a value in a secret or configmap with a key containing "flag", "token", or "password".