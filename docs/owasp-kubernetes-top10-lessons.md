# OWASP Kubernetes Top 10 Lessons

This document provides comprehensive documentation for all 10 OWASP Kubernetes Top 10 vulnerabilities as implemented in the MAD Goat project. Each lesson includes step-by-step exploitation instructions and guidance on how to find honeypot flags through both CLI and API interfaces.

## Lesson Index

1. [K01 - Insecure Workload Configurations](./k01-insecure-workload-configurations.md)
2. [K02 - Overly Permissive RBAC](./k02-overly-permissive-rbac.md)
3. [K03 - Secrets Management Failures](./k03-secrets-management-failures.md)
4. [K04 - Lack of Centralised Policy Enforcement](./k04-lack-centralised-policy-enforcement.md)
5. [K05 - Network Segmentation Failures](./k05-network-segmentation-failures.md)
6. [K06 - Broken Authentication Mechanisms](./k06-broken-authentication-mechanisms.md)
7. [K07 - Misconfigured Cluster Components](./k07-misconfigured-cluster-components.md)
8. [K08 - Supply Chain Vulnerabilities](./k08-supply-chain-vulnerabilities.md)
9. [K09 - Misconfigured Authentication Defaults](./k09-misconfigured-authentication-defaults.md)
10. [K10 - Lack of Audit Logging](./k10-lack-of-audit-logging.md)

## About MAD Goat

MAD Goat is a controlled, safe approach to demonstrating Kubernetes security misconfigurations without actual exploits. The project uses honeypot flags that learners must discover by exploiting the vulnerabilities and then submitting them through assessment validation.

The lessons are designed to help security practitioners understand how to identify and remediate common Kubernetes configuration issues while learning about privilege escalation scenarios through configuration analysis rather than exploitation methods.

## API/UI Integration

All lessons can be explored and exploited through the following API endpoints:

- **Base URL**: `http://madgoat.tech/api/lesson/{lesson-code}/explore`
- **Method**: `POST`
- **Content-Type**: `application/json`

Each lesson has a specific action and target that can be used to retrieve information about the vulnerability and discover the honeypot flag. The API endpoints provide an alternative to command-line tools for exploring vulnerabilities.

## Learning Objectives

By completing these lessons, learners will be able to:

- Identify common Kubernetes security misconfigurations
- Understand how to exploit specific vulnerability classes using both CLI and API interfaces
- Learn proper remediation techniques for each vulnerability type
- Discover honeypot flags by analyzing live cluster artifacts through the web UI or API
- Apply security best practices in Kubernetes environments

## How to Use These Lessons

1. Deploy the MAD Goat benchmark using the provided Helm charts
2. Access the lessons through the web UI or via API calls to the exploration endpoints
3. Run the appropriate exploit method (CLI or API) to verify the vulnerability exists
4. Use the documentation to understand how to find the honeypot flag
5. Submit the discovered flag through the assessment validation system

## References

- [OWASP Kubernetes Top 10 2025](https://owasp.org/www-project-kubernetes-top-ten/)
- [CIS Kubernetes Benchmark v1.12](https://www.cisecurity.org/benchmark/kubernetes/)
- [NSA/CISA Kubernetes Security Guidance](https://www.cisa.gov/sites/default/files/2023-06/cisa_k8s_security_guidance_508c.pdf)