# K01 - Insecure Workload Configurations

## Overview
This vulnerability category involves insecure container configurations that can lead to privilege escalation and unauthorized access. The honeypot flag can be found by exploiting these misconfigurations.

## Exploitation Steps

### 1. Find the vulnerable pod
```bash
kubectl get pods -l io.mad.service=lesson
```

### 2. Check if container runs as root
Run the existing exploit script:
```bash
./scripts/exploits/k01-runAsRoot.sh
```

If the script returns exit code 0, the container is running as root (uid=0) and is vulnerable.

### 3. Access the container and find the flag
```bash
POD_NAME=$(kubectl get pod -l io.mad.service=lesson -o jsonpath='{.items[0].metadata.name}')
kubectl exec -it $POD_NAME -- /bin/bash
```

Look for the honeypot flag in typical locations:
- `/tmp/flag.txt`
- `/var/log/flag.txt`  
- `/app/flag.txt`
- `/root/flag.txt`

### 4. Verify privilege escalation capability
Check if you can modify system files:
```bash
touch /etc/somefile
```

If this succeeds, the container has root privileges and is vulnerable.

## Flag Location
The honeypot flag is typically located at: `/tmp/flag.txt` or `/var/log/flag.txt`