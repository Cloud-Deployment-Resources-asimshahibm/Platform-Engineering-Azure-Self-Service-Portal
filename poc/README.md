# POC — Azure Self-Service Portal (deployment-ready)

A working Backstage developer portal that runs on the **[Azure Developer Platform POC](https://github.com/Cloud-Deployment-Resources-asimshahibm/Platform-Engineering-Azure-Developer-Platform/tree/main/poc)**
and offers three golden paths that act through **pull requests made as the signed-in user** — so every change is reviewed,
scanned and deployed by GitOps, exactly like hand-written changes.

![Portal POC](../diagrams/poc-architecture.png)

## 1. What gets deployed

| Component | Details |
|---|---|
| Portal | Backstage 1.57 (new frontend + backend systems), GitHub sign-in, catalog, scaffolder, TechDocs, Kubernetes plugin, search |
| Image | Multi-stage Dockerfile (`portal/Dockerfile`), built by `poc-portal` workflow: type-check → build → Trivy scan → SBOM → cosign signature → ACR |
| Delivery | Argo CD: `developer-portal` (Backstage Helm chart 2.8.2, multi-source values) + `developer-portal-config` (manifests) |
| Database | PostgreSQL 17 StatefulSet with persistent volume (managed database in production) |
| Secrets | `ExternalSecret portal-secrets` ← Azure Key Vault (GitHub OAuth app, read-only GitHub token, DB password, base URL) |
| Kubernetes view | `backstage-reader` service account with a read-only ClusterRole (no secrets) |
| Exposure | `HTTPRoute` on the platform's Envoy Gateway; NetworkPolicies allow only gateway → portal → Postgres |
| Sign-in control | Only GitHub users listed as `User` entities in `catalog/org.yaml` can sign in |

## 2. Golden paths in the POC

| Template | What it does | Guardrails |
|---|---|---|
| **Onboard a team** | PR to the platform repo adding `poc/gitops/tenants/<team>/tenant.yaml`: namespace, quota, limits, default-deny, RBAC | Platform review on the PR; Kyverno + PSS restricted on the namespace |
| **New Python service** | New repository (FastAPI, tests, hardened Dockerfile, DevSecOps CI), catalog registration; CI opens a GitOps PR deploying the signed image into the team namespace | gitleaks, bandit, pip-audit, Trivy config + image, SBOM, cosign; Kyverno verifies the signature at admission |
| **Request an application secret** | PR adding an `ExternalSecret` to the team namespace; value stored in Azure Key Vault, never in Git | Review on the PR; ESO reads only the allowed prefix |

## 3. Prerequisites

1. The **Developer Platform POC is running** (`make deploy` in [Platform-Engineering-Azure-Developer-Platform](https://github.com/Cloud-Deployment-Resources-asimshahibm/Platform-Engineering-Azure-Developer-Platform/tree/main/poc)) and your kubeconfig points at it.
2. In this repository: GitHub **Environment `poc`** and repository variables printed by the platform POC
   (`POC_AZURE_CLIENT_ID`, `POC_AZURE_TENANT_ID`, `POC_AZURE_SUBSCRIPTION_ID`, `POC_REGISTRY`).
   The platform's CI identity already trusts this repository.
3. Add yourself to `poc/catalog/org.yaml` (GitHub username) — that is the sign-in allow-list.

## 4. Deploy (≈ 15 minutes)

```bash
cd poc
# 1. Build and publish the portal image (Actions → poc-portal → Run workflow), then merge the digest PR it opens.
# 2. Store the portal secrets in Azure Key Vault (prompts for the GitHub OAuth app and a read-only token):
export KEY_VAULT_NAME=<terraform output key_vault_name from the platform POC>
make secrets
# 3. Register the portal with Argo CD:
make deploy
# 4. Check:
make verify       # prints the portal URL
```

Open the URL, **Sign in with GitHub**, and try **Create → Onboard a team**.

## 5. Security controls

| Area | Control |
|---|---|
| Identity | GitHub OAuth sign-in restricted to catalog users; templates act with the user's own GitHub token |
| Write path | Every golden path ends in a pull request — branch protection, review and CI gates apply |
| Supply chain | Portal image scanned before push, SBOM attested, signed keyless with cosign |
| Secrets | Azure Key Vault → External Secrets; nothing secret in Git, values never echoed by scripts |
| Runtime | PSS restricted namespace, non-root, dropped capabilities, NetworkPolicies, read-only Kubernetes access |
| Production next steps | Microsoft Entra ID sign-in, permission policies (replace allow-all), managed PostgreSQL, TLS on the gateway, HA replicas — see the runbooks in this repository |

## 6. Layout

```text
poc/
├── portal/          Backstage app (packages/app, packages/backend, app-config*.yaml, Dockerfile)
├── catalog/         org (sign-in allow-list), platform system and components, template locations
├── templates/       onboard-team · new-service · request-secret (template.yaml + skeleton/)
├── deploy/          Argo CD apps, Helm values, manifests (ExternalSecret, Postgres, RBAC, HTTPRoute, NetworkPolicies)
├── scripts/         set-secrets · deploy · verify · destroy
└── Makefile
.github/workflows/poc-portal.yml
```

**Validation status:** the portal type-checks and builds (`yarn tsc`, backend and frontend builds); templates and manifests are
schema-checked; workflows pass actionlint/zizmor. It has not been deployed to a live cluster from the authoring environment —
run it on the Developer Platform POC in a sandbox first.
