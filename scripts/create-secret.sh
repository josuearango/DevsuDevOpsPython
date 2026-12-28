#!/usr/bin/env bash
# Creates the application secret with random values, straight in the cluster. Nothing is written to disk.
set -euo pipefail
kubectl apply -f k8s/namespace.yaml
password=$(openssl rand -hex 24)
kubectl -n devsu-app create secret generic app-secret \
  --from-literal=DJANGO_SECRET_KEY="$(openssl rand -hex 32)" \
  --from-literal=POSTGRES_PASSWORD="$password" \
  --from-literal=DATABASE_URL="postgres://devsu:$password@postgres:5432/devsu"
