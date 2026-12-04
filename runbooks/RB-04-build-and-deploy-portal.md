# RB-04 · Build the portal app and deploy with Argo CD

| | |
|---|---|
| **Portal** | Azure Self-Service Portal |
| **Owner** | Platform engineers |
| **Duration** | 1–2 weeks |

## Prerequisites

- RB-02, RB-03 complete.

## Procedure

1. **Scaffold:** `npx @backstage/create-app@latest` → `portal/`; enable new backend system; add plugins from [docs/01-PORTAL-DESIGN.md](../docs/01-PORTAL-DESIGN.md#2-plugins).
2. **Config:** `app-config.production.yaml` from [examples/](../examples/app-config.production.yaml); all secrets via env from ExternalSecrets.
3. **Image:** multi-stage build (`yarn build:backend`), distroless/Node runtime, non-root, read-only FS; built by the platform's
   reusable workflow → scans → SBOM → cosign → provenance → Azure Container Registry by digest.
4. **Helm values** ([examples/backstage-values.yaml](../examples/backstage-values.yaml)): 3 replicas, topology spread, PDB, HPA,
   probes `/.backstage/health/v1/readiness|liveness`, resources, service account with Microsoft Entra Workload ID.
5. **Argo CD application** ([examples/argocd-portal-app.yaml](../examples/argocd-portal-app.yaml)) in the platform project; staging first, then prod via release (F6).
6. **Kyverno:** add `*/platform/backstage*` to the verify-images policy.

## Verification

```bash
kubectl -n backstage get pods,ingress,externalsecrets
curl -sf https://portal.<domain>/.backstage/health/v1/readiness
```

## Evidence

PRs and approvals, pipeline/Terraform logs, verification output, change record (ServiceNow).
