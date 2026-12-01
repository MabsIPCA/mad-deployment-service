#!/usr/bin/env bash
set -euo pipefail
script_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
repo_root=$(cd -- "$script_dir/../.." && pwd)
lesson_source=${1:-"$repo_root/../mad-lessons-service"}
web_source=${2:-"$repo_root/../mad-web-app"}
build_root=$(mktemp -d)
trap 'rm -rf -- "$build_root"' EXIT
for service in lesson webapp; do
  source_dir=$lesson_source
  if [[ $service == webapp ]]; then source_dir=$web_source; fi
  mkdir -p "$build_root/$service"
  tar --exclude=node_modules --exclude=.git --exclude=dist --exclude='.env*' -C "$source_dir" -cf - . | tar -C "$build_root/$service" -xf -
  cp "$script_dir/Dockerfile.$service" "$build_root/$service/Dockerfile"
done
cp "$script_dir/web.env" "$build_root/webapp/.env.production"
docker build -t madgoat-lessons:k8s-local-v2 "$build_root/lesson"
docker build -t madgoat-webapp:k8s-local-v2 "$build_root/webapp"
minikube image load madgoat-lessons:k8s-local-v2 madgoat-webapp:k8s-local-v2
