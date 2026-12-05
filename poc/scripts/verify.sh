#!/usr/bin/env bash
set -uo pipefail
fail=0
check() { if eval "$2" >/dev/null 2>&1; then echo "PASS  $1"; else echo "FAIL  $1"; fail=1; fi; }
check "portal apps Synced/Healthy" "! kubectl -n argocd get application developer-portal developer-portal-config -o jsonpath='{range .items[*]}{.status.sync.status}/{.status.health.status}{\"\\n\"}{end}' | grep -v Synced/Healthy"
check "secrets synced"             "kubectl -n developer-portal get externalsecret portal-secrets -o jsonpath='{.status.conditions[0].status}' | grep -q True"
check "postgres ready"             "kubectl -n developer-portal rollout status statefulset/portal-postgres --timeout=60s"
check "portal ready"               "kubectl -n developer-portal rollout status deploy/developer-portal --timeout=120s"
ADDR=$(kubectl -n gateway get gateway platform -o jsonpath='{.status.addresses[0].value}')
check "portal health via gateway"  "curl -sf http://$ADDR/.backstage/health/v1/readiness"
echo "Portal: http://$ADDR"
exit $fail
