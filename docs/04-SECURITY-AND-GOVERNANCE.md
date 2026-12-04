# Security and Governance — Azure Self-Service Portal

## 1. Threat model (STRIDE summary)

| Threat | Example | Mitigation |
|---|---|---|
| Spoofing | Stolen session | Microsoft Entra ID MFA + device trust, short sessions, WAF bot rules |
| Tampering | Malicious template change | CODEOWNERS on templates, template tests, signed releases, PR review |
| Repudiation | "I didn't run that" | Templates act as the user; Backstage audit events + GitHub/ServiceNow/HCP Terraform logs in SIEM |
| Information disclosure | Seeing other teams' secrets or findings | Permission policies by ownership; no secrets in portal; read-only scoped tokens |
| Denial of service | Scaffolder flood | Rate limits per user, task concurrency limits, HPA, WAF rate rules |
| Elevation of privilege | Portal used to change prod directly | No cloud write roles, no cluster-admin; all changes via PR + policy + approvals |

## 2. Identities used by the portal

| Identity | Permissions | Stored in |
|---|---|---|
| User OAuth (GitHub) | The user's own repo rights | Session only |
| GitHub App (catalog) | Read contents/metadata/members | Azure Key Vault / Vault |
| HCP Terraform team token | Queue runs in no-code / module workspaces of allowed projects | Vault |
| ServiceNow integration user | Create/read change, GRC exception, CMDB read | Vault |
| Microsoft Entra Workload ID for the portal pod | AKS RBAC Reader; Storage Blob Data Reader on TechDocs container | — (federated) |
| Datadog / PagerDuty / Sonar / Snyk / Wiz | Read-only API tokens | Vault |

## 3. DevSecOps for the portal itself

| Stage | Control |
|---|---|
| Code | CodeQL, SonarQube, gitleaks, Snyk (npm), dependency review; `yarn npm audit` |
| Build | Distroless Node runtime image, Trivy + Snyk Container, SBOM, cosign signature, SLSA provenance |
| Deploy | Kyverno verify-images, PSS restricted, read-only root FS, NetworkPolicy (egress allow-list), no service-account token automount except where needed |
| Run | WAF, CrowdStrike/Falco, Defender for Cloud, Datadog ASM (optional), pen test before GA and annually |
| Patch | Monthly Backstage upgrade; critical CVEs in dependencies within 7 days |

## 4. Governance

- Template catalogue owned by the platform product manager; every template has an owner, version, test and runbook.
- Approval rules live in the target systems (GitHub rulesets, HCP Terraform policies, ServiceNow change policies, Microsoft Entra ID access policies), not in the portal.
- Quarterly review: permission policy, integration tokens, template usage, exception register.

## 5. Compliance evidence

| Requirement | Evidence source |
|---|---|
| Change management | ServiceNow change records linked to PRs and deployments |
| Access control | Microsoft Entra ID access reviews, PIM/JIT logs |
| Secure SDLC | SARIF, scan reports, SBOMs, signatures, provenance |
| Logging | SIEM retention reports |
| Asset inventory | Backstage catalog ↔ ServiceNow CMDB reconciliation |
