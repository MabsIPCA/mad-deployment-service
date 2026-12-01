#!/usr/bin/env bash
set -euo pipefail

# Match the Traefik dependency in helm/charts/madgoat-infra/Chart.yaml.
helm repo add traefik https://traefik.github.io/charts --force-update
helm upgrade --install traefik traefik/traefik --version 37.1.2 \
  --namespace default --values k8s/infra/traefik/values.yaml --wait --timeout 180s
kubectl wait --for=condition=Established --timeout=60s \
  crd/ingressroutes.traefik.io crd/middlewares.traefik.io

kubectl apply -f k8s/infra/traefik/dashboard.yaml


kubectl apply -f k8s/envs
kubectl apply -f k8s/db

kubectl create configmap realm-config --from-file=k8s/infra/keycloak/realm-config.json \
  --dry-run=client -o yaml | kubectl apply -f -
for manifest in k8s/infra/keycloak/*.yaml; do
  kubectl apply -f "$manifest"
done
kubectl apply -f k8s/infra/minio
kubectl apply -f k8s/infra/rabbitmq

kubectl apply -f k8s/mad
kubectl apply -f k8s/services/docs
kubectl apply -f k8s/services/lesson
kubectl apply -f k8s/services/scoreboard
kubectl apply -f k8s/services/webapp
kubectl apply -f k8s/services/profile
kubectl apply -f k8s/services/k08-metadata

kubectl apply -f k8s/infra/traefik/ingressRoutes.yaml
