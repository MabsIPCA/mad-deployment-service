# OWASP Kubernetes Top 10 Security Vulnerabilities - Learning Guide

This document provides a comprehensive guide to understanding and exploiting the OWASP Top 10 Kubernetes vulnerabilities as implemented in the MAD Goat project. Each lesson demonstrates how to find honeypot flags through exploitation of specific security misconfigurations.

## Vulnerability Lessons

### [K01 - Insecure Workload Configurations](./k01-insecure-workload-configurations.md)
- **Description**: Insecure container configurations that allow privilege escalation
- **Exploitation**: Run containers as root to gain elevated privileges
- **Flag Location**: `/tmp/flag.txt` or `/var/log/flag.txt`

### [K02 - Overly Permissive RBAC](./k02-overly-permissive-rbac.md)
- **Description**: Excessive permissions granted through Role-Based Access Control
- **Exploitation**: Access secrets and resources beyond normal permissions
- **Flag Location**: Secret named `flag-secret` in default namespace

### [K03 - Secrets Management Failures](./k03-secrets-management-failures.md)
- **Description**: Storing sensitive information in plaintext within ConfigMaps and Secrets
- **Exploitation**: Extract plaintext credentials from configuration resources
- **Flag Location**: In secret or configmap data fields containing "flag{"

### [K04 - Lack of Centralised Policy Enforcement](./k04-lack-centralised-policy-enforcement.md)
- **Description**: Absence of centralized policy enforcement mechanisms like Pod Security Admission
- **Exploitation**: Deploy privileged containers that should have been blocked
- **Flag Location**: Privileged containers or resources created without policy validation

### [K05 - Network Segmentation Failures](./k05-network-segmentation-failures.md)
- **Description**: Inadequate network segmentation allowing unauthorized communication
- **Exploitation**: Access services that should be isolated
- **Flag Location**: In accessible internal resources or service configurations

### [K06 - Broken Authentication Mechanisms](./k06-broken-authentication-mechanisms.md)
- **Description**: Exposing management interfaces without proper authentication
- **Exploitation**: Access exposed dashboard UIs and services
- **Flag Location**: In management interface configurations

### [K07 - Misconfigured Cluster Components](./k07-misconfigured-cluster-components.md)
- **Description**: Misconfigurations in core cluster components like kubelet
- **Exploitation**: Access cluster resources through compromised components
- **Flag Location**: In kubelet configuration files or component interfaces

### [K08 - Supply Chain Vulnerabilities](./k08-supply-chain-vulnerabilities.md)
- **Description**: Insecure practices in service accounts and cloud integrations
- **Exploitation**: Exploit service account permissions and cloud provider credentials
- **Flag Location**: In service account secrets or cloud integration configurations

### [K09 - Misconfigured Authentication Defaults](./k09-misconfigured-authentication-defaults.md)
- **Description**: Insecure default authentication configurations in applications
- **Exploitation**: Access applications using default credentials
- **Flag Location**: In Keycloak configuration or default admin credentials

### [K10 - Lack of Audit Logging](./k10-lack-of-audit-logging.md)
- **Description**: Absence of proper audit logging in the Kubernetes API server
- **Exploitation**: Perform actions without audit trail
- **Flag Location**: In API server configuration or missing audit log files

## Learning Objectives

1. Understand how each vulnerability can be exploited in a Kubernetes environment
2. Learn to identify security misconfigurations through hands-on exploitation
3. Practice finding honeypot flags in vulnerable systems
4. Gain experience with Kubernetes security tools and techniques

## Prerequisites

- Access to a Kubernetes cluster (Minikube recommended)
- Basic knowledge of Kubernetes concepts
- Understanding of security principles and vulnerability exploitation

## Usage Instructions

1. Run the existing exploit scripts to demonstrate each vulnerability:
   ```bash
   ./scripts/exploits/k01-runAsRoot.sh
   ./scripts/exploits/k02-clusterAdminBinding.sh
   # etc.
   ```

2. Follow the documentation for each lesson to understand exploitation techniques

3. Use the honeypot flags to verify successful exploitation and learning outcomes