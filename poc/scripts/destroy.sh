#!/usr/bin/env bash
set -euo pipefail
kubectl -n argocd delete application developer-portal developer-portal-config --wait=true --timeout=5m || true
kubectl delete namespace developer-portal --wait=true --timeout=5m || true
echo "Portal removed. Secrets remain in the cloud secret store (delete them if the POC is finished)."
