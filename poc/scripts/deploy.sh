#!/usr/bin/env bash
# Registers the portal with the platform's Argo CD (the Developer Platform POC must be running).
set -euo pipefail
cd "$(dirname "$0")/.."
kubectl -n argocd get deploy argocd-server >/dev/null || { echo "Deploy the Developer Platform POC first."; exit 1; }
kubectl apply -f deploy/argocd-apps.yaml
echo "Argo CD is syncing the portal: kubectl -n argocd get applications developer-portal developer-portal-config -w"
