# K08 - Supply Chain Vulnerabilities

## Overview
This vulnerability involves insecure practices in the supply chain, particularly around service accounts and cloud provider integrations. The honeypot flag can be found by exploiting these supply chain misconfigurations.

## Exploitation Steps

### 1. Check for default service accounts
```bash
kubectl get sa --all-namespaces
kubectl describe sa default -n <namespace>
```

Look for:
- Service accounts with excessive permissions
- Default service accounts with cluster-admin rights

### 2. Check workload identity (if applicable)
```bash
kubectl get serviceaccounts --all-namespaces -o yaml
```

### 3. Look for cloud provider credentials
Check if any service accounts have cloud provider tokens:
```bash
kubectl get secrets --all-namespaces | grep -i cloud
kubectl get secrets --all-namespaces | grep -i aws
kubectl get secrets --all-namespaces | grep -i gcp
```

### 4. Find the honeypot flag
Look for flags in:
- Service account token secrets
- Cloud provider credential files
- Any exposed sensitive information from cloud integrations

## Flag Location
The honeypot flag is typically located in service account secrets or cloud provider integration configurations.