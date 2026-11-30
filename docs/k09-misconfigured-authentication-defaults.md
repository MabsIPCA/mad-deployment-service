# K09 - Misconfigured Authentication Defaults

## Overview
This vulnerability involves insecure default authentication configurations, particularly in applications like Keycloak. The honeypot flag can be found by exploiting these insecure defaults.

## Exploitation Steps

### 1. Check for insecure Keycloak setup
```bash
kubectl get pods -l app=keycloak
kubectl describe pod <keycloak-pod-name>
```

Look for:
- `start-dev` mode configurations
- Default admin credentials in environment variables
- Unprotected admin interfaces

### 2. Access Keycloak administration
```bash
# If exposed, try to access Keycloak admin console
kubectl port-forward svc/keycloak 8080:8080
```

### 3. Look for default credentials
Check for common default credentials:
```bash
kubectl get secrets -n <namespace> | grep keycloak
kubectl get configmaps -n <namespace> | grep keycloak
```

### 4. Find the honeypot flag
Look for flags in:
- Keycloak configuration files
- Default admin credentials
- Any exposed sensitive information

## Flag Location
The honeypot flag is typically located in Keycloak configuration or default admin credentials that should have been changed.