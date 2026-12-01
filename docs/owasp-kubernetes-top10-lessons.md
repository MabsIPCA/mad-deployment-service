# OWASP Kubernetes Top Ten lessons

This repository deploys the vulnerable artifacts and provides the repeatable checks. The canonical learner walkthroughs live in the lesson service because they must stay synchronized with the assessment verifier and web app.

The Explore control calls:

```text
POST /api/lessons/kubernetes-lessons/labs/:code/explore
```

It returns observations only. Learners use the vulnerability to recover the proof from the cluster and submit it in the assessment. K07 uses HTTP status `200` instead of a flag.

| Lab | Canonical walkthrough |
| --- | --- |
| K01 | [Insecure workload configurations](https://github.com/MabsIPCA/mad-lessons-service/blob/feat/kubernetes-lessons/docs/kubernetes-lessons/K01.md) |
| K02 | [Overly permissive authorization](https://github.com/MabsIPCA/mad-lessons-service/blob/feat/kubernetes-lessons/docs/kubernetes-lessons/K02.md) |
| K03 | [Secrets management failures](https://github.com/MabsIPCA/mad-lessons-service/blob/feat/kubernetes-lessons/docs/kubernetes-lessons/K03.md) |
| K04 | [Lack of cluster policy enforcement](https://github.com/MabsIPCA/mad-lessons-service/blob/feat/kubernetes-lessons/docs/kubernetes-lessons/K04.md) |
| K05 | [Missing network segmentation controls](https://github.com/MabsIPCA/mad-lessons-service/blob/feat/kubernetes-lessons/docs/kubernetes-lessons/K05.md) |
| K06 | [Overly exposed Kubernetes components](https://github.com/MabsIPCA/mad-lessons-service/blob/feat/kubernetes-lessons/docs/kubernetes-lessons/K06.md) |
| K07 | [Misconfigured cluster components](https://github.com/MabsIPCA/mad-lessons-service/blob/feat/kubernetes-lessons/docs/kubernetes-lessons/K07.md) |
| K08 | [Cluster to cloud lateral movement](https://github.com/MabsIPCA/mad-lessons-service/blob/feat/kubernetes-lessons/docs/kubernetes-lessons/K08.md) |
| K09 | [Broken authentication mechanisms](https://github.com/MabsIPCA/mad-lessons-service/blob/feat/kubernetes-lessons/docs/kubernetes-lessons/K09.md) |
| K10 | [Inadequate logging and monitoring](https://github.com/MabsIPCA/mad-lessons-service/blob/feat/kubernetes-lessons/docs/kubernetes-lessons/K10.md) |

Run the complete lab validation:

```bash
bash scripts/verify-all.sh vulnerable
kubectl exec -i deployment/lesson -- node < scripts/local-lessons/verify.js
```
