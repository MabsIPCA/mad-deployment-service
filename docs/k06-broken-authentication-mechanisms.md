# K06 - Broken Authentication Mechanisms

## Overview
This vulnerability involves exposing management interfaces without proper authentication, allowing unauthorized access. The honeypot flag can be found by exploiting these exposed interfaces.

## Exploitation Steps

### 1. Identify exposed management interfaces
```bash
kubectl get svc --all-namespaces | grep -i traefik
kubectl get svc --all-namespaces | grep -i rabbitmq
kubectl get pods --all-namespaces | grep -i dashboard
```

### 2. Check service configurations
```bash
kubectl get svc <service-name> -n <namespace> -o yaml
kubectl describe svc <service-name> -n <namespace>
```

### 3. Access exposed services
Try to access services that should be protected:
```bash
# If Traefik dashboard is exposed
kubectl port-forward svc/traefik-dashboard 8080:8080

# If RabbitMQ management UI is exposed  
kubectl port-forward svc/rabbitmq-mgmt 15672:15672
```

### 4. Find the honeypot flag
Look for flags in:
- Management interface dashboards
- Configuration files accessible through these interfaces
- Any credentials or tokens exposed

## Flag Location
The honeypot flag is typically located in management interface configurations or accessible through dashboard UIs.