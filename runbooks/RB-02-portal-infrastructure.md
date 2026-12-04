# RB-02 · Portal infrastructure on Azure Kubernetes Service (AKS)

| | |
|---|---|
| **Portal** | Azure Self-Service Portal |
| **Owner** | Platform engineers |
| **Duration** | 1 week |

## Prerequisites

- RB-01 complete; HCP Terraform workspace `portal-<env>`.

## Procedure

1. **Terraform (portal stack):** Azure Database for PostgreSQL – Flexible Server (`backstage` database, private endpoint, CMK, PITR, HA in prod); Azure Blob Storage bucket/container
   `techdocs` (private, versioned); workload identity for the portal service account with read access to TechDocs and
   AKS RBAC Reader; optional cache.
2. **Namespace** `backstage` via the tenant golden path (quota, NetworkPolicy default-deny, Kyverno policies).
3. **ExternalSecrets** for: OIDC client secret, GitHub OAuth/App credentials, DB password (or IAM / Entra auth to the DB), integration tokens.
4. **Ingress:** Azure Front Door Premium + WAF policy (or Application Gateway WAF_v2 / Application Gateway for Containers); WAF policy with managed rules, bot protection, rate limit (e.g. 600 req/5 min/IP); TLS 1.2+.
5. **NetworkPolicy egress allow-list:** DB, cache, Microsoft Entra ID, GitHub, HCP Terraform, ServiceNow, Datadog, PagerDuty, Sonar/Snyk/Wiz, Kubernetes API, Argo CD.

## Verification

Pods can reach only allowed destinations (test with a debug pod); DB reachable privately; WAF logs visible in the SIEM.

## Evidence

PRs and approvals, pipeline/Terraform logs, verification output, change record (ServiceNow).
