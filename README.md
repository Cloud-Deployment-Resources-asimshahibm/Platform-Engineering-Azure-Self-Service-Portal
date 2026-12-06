# Cloud DevOps & Platform Engineering Series: 
=================================================

Design and Implementation of Enterprise "Developer Platform" and "Self-Service Portal" on AWS and Azure Platforms

## Part 4 of 4 — Enterprise Self-Service Portal on Azure: 
==========================================================

Design, production runbooks and a deployment-ready POC

**An enterprise developer portal (Backstage) on Microsoft Azure: the front door to the
[Azure Developer Platform](https://github.com/Cloud-Deployment-Resources-asimshahibm/Platform-Engineering-Azure-Developer-Platform).**

**Series:** [1. AWS Developer Platform](https://github.com/Cloud-Deployment-Resources-asimshahibm/Platform-Engineering-AWS-Developer-Platform) · [2. AWS Self-Service Portal](https://github.com/Cloud-Deployment-Resources-asimshahibm/Platform-Engineering-AWS-Self-Service-Portal) · [3. Azure Developer Platform](https://github.com/Cloud-Deployment-Resources-asimshahibm/Platform-Engineering-Azure-Developer-Platform) · [4. Azure Self-Service Portal](https://github.com/Cloud-Deployment-Resources-asimshahibm/Platform-Engineering-Azure-Self-Service-Portal)

---

## 1. High-level overview

![Portal architecture](diagrams/ssp-architecture.png)

The portal gives every engineer one place to **find** (software catalog, ownership, docs), **create** (golden-path templates),
**request** (cloud resources, secrets, access, environments, exceptions) and **operate** (deployments, health, SLOs,
on-call, cost and security findings) — without tickets and without bypassing enterprise controls.

| Layer | Components (Azure edition) |
|---|---|
| Users | Developers, data/ML engineers, engineering managers, approvers, SRE, security, FinOps |
| Front door | Front Door + WAF + App Gateway · Microsoft Entra ID SSO (MFA, device trust) |
| Portal | Backstage on Azure Kubernetes Service (AKS) — catalog, Software Templates (scaffolder), TechDocs, search, permissions, notifications, scorecards |
| Integrations (write) | GitHub (repos, PRs, workflow dispatch), HCP Terraform (modules / no-code), ServiceNow (change, CMDB, GRC), Microsoft Entra ID (access) |
| Integrations (read) | Kubernetes, Argo CD, GitHub Actions, Datadog, PagerDuty, SonarQube, Snyk, Wiz, Defender for Cloud, OpenCost / Cost Management + Billing (FOCUS exports, Jira, Confluence |
| Foundation | Azure Database for PostgreSQL – Flexible Server (portal DB), Azure Key Vault / Vault, Azure Blob Storage (TechDocs), Microsoft Entra Workload ID, Datadog + Microsoft Sentinel |

**Design rules:** golden paths, not gates · every change is a pull request or a governed API call made *as the user* ·
the portal holds no cloud write permissions and no cluster-admin · same security gates for portal-initiated and hand-written
changes · platform as a product with metrics.

---

## 2. Summary

**What.** A Backstage-based internal developer portal for Microsoft Azure that exposes the developer platform's capabilities as
ten golden paths. Teams onboard, create services, request resources, secrets, access and environments, release with
change control, manage security exceptions and decommission. Each golden path is a versioned template with validation,
approvals and an audit trail.

**Why.** Backstage is the de-facto open-source standard: 3,400+ adopting organisations and ~89 % share among IDP frameworks
(Jan 2026, [Roadie](https://roadie.io/backstage-spotify/)). The portal also connects the tools large enterprises already run.
ServiceNow is used by ~90 % of the Fortune 500, GitHub by 90 %+ of the Fortune 100, Atlassian by 80 % of the Fortune 500 and
PagerDuty by about two-thirds of the Fortune 100. Developers get one interface instead of a dozen consoles.

**How it stays secure.** Microsoft Entra ID SSO with MFA and device trust. Permission policies by ownership group. Templates act
with the user's own GitHub token through PRs. Infrastructure changes go through HCP Terraform with policy as code. Releases go
through ServiceNow change and re-verification. Access goes through just-in-time, time-bound grants. Every action is
audited to Microsoft Sentinel. The portal image is built, scanned (SAST/SCA/container), signed and admitted like any
workload. It runs behind a WAF with restricted pod security and default-deny network policies. Its secrets come from
Azure Key Vault / Vault via Microsoft Entra Workload ID.

**How it is delivered.** 20 weeks to GA in five phases: discovery, foundation (portal + SSO + catalog), golden paths I
(create & ship), golden paths II (governance: resources, access, secrets, exceptions, decommission) and scale + GA. The
team is about 6–7 engineers plus a product manager. Success metrics: time-to-first-deploy, onboarding lead time,
template adoption, ticket deflection, DORA, DevEx survey, portal SLO 99.9 %.

**This repository** contains the portal design, project plan, ten golden-path process flows with swimlane diagrams,
security and governance model, **12 implementation runbooks**, and starter configuration (Backstage `app-config`, Helm
values, Argo CD app, four Software Templates, catalog entities, TechDocs CI).

---

## 3. Step-by-step workflows (each stage, with security end to end)

![Golden-path lifecycle](diagrams/ssp-e2e-lifecycle.png)

### Stage A — Sign in and discover
1. User opens `https://portal.<domain>` → Front Door + WAF + App Gateway (managed rule sets, bot protection, rate limiting) → ingress → Backstage.
2. Sign-in with **Microsoft Entra ID** (OIDC): MFA, device compliance, session lifetime. The sign-in resolver maps the user to a catalog `User`
   synced from the directory; group membership drives Backstage **permission policies**.
3. User sees owned and public entities, TechDocs, scorecards, deployments, SLOs, on-call, open incidents, cost and security findings.

*Security:* WAF, SSO + MFA, least-privilege permissions, audit events to the SIEM.

### Stage B — Onboard (F1)
1. Engineering manager runs *Onboard a product team*. The form validates group ids, cost centre and the quota-tier enum.
2. Template opens a PR (as the user) with `tenants/<team>.yaml` and Terraform inputs. CI runs schema validation, **OPA** policy, **Checkov** and a
   **`terraform plan`** comment.
3. Platform team approves (CODEOWNERS). **HCP Terraform** vends subscriptions, budgets and workload identities. **Argo CD** creates
   namespaces, ResourceQuota, RBAC, default-deny NetworkPolicy and the AppProject. ServiceNow, PagerDuty and Datadog teams are created via APIs.

*Security:* policy as code, separation of duties, default-deny networking, budgets, scoped identities.

### Stage C — Create and build (F2, F8)
1. Developer runs a service template. The skeleton includes a secure Dockerfile (non-root, distroless), tests, OpenTelemetry, a Helm chart,
   `catalog-info.yaml`, TechDocs and a CI caller of the **platform's reusable workflows**, so the gates cannot be removed.
2. Repository created with **rulesets** (reviews, CODEOWNERS, required checks, signed commits), **secret scanning push protection**, **CodeQL**
   and **Dependabot**; SonarQube and Snyk projects created.
3. Every PR: **gitleaks**, **CodeQL** + **SonarQube** (SAST), **Snyk** (SCA, licences), **Checkov / Trivy config** (IaC), **Kyverno CLI**,
   **zizmor**. On merge: image built from a golden base via **Artifactory** (Curation/Xray), **Trivy** + **Snyk Container** scan before push,
   **Syft** SBOM, **cosign** signature, **SLSA provenance**, push by digest to **Azure Container Registry**.

*Vulnerability policy:* fixable critical/high block; SLAs 7 / 30 / 90 days; exceptions only via F9.

### Stage D — Provision and configure (F3, F5)
1. Resource template → PR with a **registry module** call → HCP Terraform plan + **cost estimate** → **Sentinel/OPA** + **Checkov/Wiz** run tasks →
   approval → apply with dynamic credentials → Azure Policy and Defender for Cloud evaluate the resource.
2. Secrets path template → Vault policy/role PR → value written by the owner (never in Git) → **External Secrets** sync → rotation schedule.

### Stage E — Test and deploy (F2, F4)
1. GitOps PR → **Argo CD** sync to dev/test → **Kyverno** verifies the signature (platform build workflow identity) and digest, and enforces
   Pod Security *restricted*, resource limits and allowed registries.
2. Preview environments per PR (ApplicationSet PR generator) with **OWASP ZAP** DAST and e2e tests; auto-deleted.

### Stage F — Release (F6)
1. Release template → **re-verification** (signature, provenance, fresh CVE scan, DAST status) → **ServiceNow change** created with evidence →
   standard change auto-approved / normal change to CAB → prod PR merged with the **same digest** → **Argo Rollouts** canary with Datadog
   SLO analysis and automatic rollback → change closed, CMDB updated.

### Stage G — Operate (portal as the single pane)
1. Service page: Kubernetes and Argo CD status, CI runs, **Datadog** dashboards and SLOs, **PagerDuty** on-call and incidents,
   **SonarQube/Snyk/Wiz** findings, Defender for Cloud recommendations, **OpenCost** cost, Jira issues, TechDocs runbooks.
2. Runtime detection: **CrowdStrike Falcon**, **Falco**, Defender for Cloud; SIEM correlation in **Microsoft Sentinel**.

### Stage H — Govern (F7, F9)
1. Access: just-in-time, time-bound grants through Microsoft Entra ID with manager + owner approval; quarterly access reviews; break-glass audited.
2. Exceptions: risk acceptance in ServiceNow GRC with compensating controls and ≤ 90-day expiry; scanners reopen at expiry.

### Stage I — Retire (F10)
1. Pre-checks (no dependants, retention) → removal PR → approvals → Argo CD prune → Terraform destroy with soft delete → CMDB and
   PagerDuty retired → repository archived → cost close-out.

### Golden paths at a glance

| ID | Golden path | Requester | Approval | Target lead time |
|---|---|---|---|---|
| F1 | Onboard a product team | Engineering manager | Platform team (CODEOWNERS) | < 1 working day |
| F2 | Create a new service (golden path) | Developer | Team lead merges deployment PR | < 1 hour to dev |
| F3 | Request a cloud resource | Developer | Team lead (+ platform for prod / high cost) | < 1 working day |
| F4 | Create an ephemeral preview environment | Developer | None (nonprod, time-boxed) | < 15 minutes |
| F5 | Request a secret path and rotate secrets | Developer | Team lead for prod paths | < 1 hour |
| F6 | Release to production with a ServiceNow change | Service owner | Standard change auto-approved; normal change via CAB | Same day in window |
| F7 | Request access (just-in-time) | Any engineer | Manager + resource owner | < 4 working hours |
| F8 | Register an existing (brownfield) service | Service owner | None | < 1 day |
| F9 | Request a security exception (risk acceptance) | Service owner | Security owner (CISO delegate for critical) | < 3 working days |
| F10 | Decommission a service or offboard a team | Service owner | Owner + platform; data owner for retention | < 2 working days |

Each flow, step by step with actor, tool and output: [docs/03-GOLDEN-PATHS-PROCESS-FLOWS.md](docs/03-GOLDEN-PATHS-PROCESS-FLOWS.md).

---

## 4. Implementation runbooks (production, enterprise level)

| # | Runbook | Phase |
|---|---|---|
| [RB-01](runbooks/RB-01-prerequisites-and-accounts.md) | Prerequisites, accounts and integrations inventory | 1 |
| [RB-02](runbooks/RB-02-portal-infrastructure.md) | Portal infrastructure on Azure Kubernetes Service (AKS) (Azure Database for PostgreSQL, secrets, ingress, WAF) | 1 |
| [RB-03](runbooks/RB-03-sso-and-org-sync.md) | SSO with Microsoft Entra ID and organisation sync | 1 |
| [RB-04](runbooks/RB-04-build-and-deploy-portal.md) | Build the portal app and deploy with Argo CD (signed image) | 1 |
| [RB-05](runbooks/RB-05-catalog-and-ownership.md) | Software catalog, ownership model and TechDocs | 1 |
| [RB-06](runbooks/RB-06-integrations.md) | Integrations: GitHub, Kubernetes, Argo CD, Datadog, PagerDuty, ServiceNow, Jira, SonarQube, Snyk, Wiz | 2 |
| [RB-07](runbooks/RB-07-golden-path-template-lifecycle.md) | Golden-path template lifecycle (design, test, release, upgrade) | 2 |
| [RB-08](runbooks/RB-08-permissions-and-rbac.md) | Permission policies and RBAC | 3 |
| [RB-09](runbooks/RB-09-operating-golden-paths.md) | Operating the golden paths F1–F10 (support model, SLAs) | 3 |
| [RB-10](runbooks/RB-10-upgrades-and-release-management.md) | Backstage upgrades and portal release management | 4 |
| [RB-11](runbooks/RB-11-backup-dr.md) | Backup, restore and DR for the portal | 4 |
| [RB-12](runbooks/RB-12-incidents-and-troubleshooting.md) | Incidents, security events and troubleshooting | 4 |

## 5. POC implementation (deployment-ready)

A working Backstage portal for this design lives in **[poc/](poc/README.md)**. It deploys onto the
[Azure Developer Platform POC](https://github.com/Cloud-Deployment-Resources-asimshahibm/Platform-Engineering-Azure-Developer-Platform/tree/main/poc) through Argo CD:

| Part | What the POC contains |
|---|---|
| Portal app | Backstage 1.57 (new frontend and backend systems), GitHub sign-in limited to catalog users, catalog, scaffolder, TechDocs, Kubernetes view |
| Golden paths | **Onboard a team** (namespace, quota, RBAC, default-deny), **New Python service** (repo, DevSecOps CI, catalog, GitOps PR), **Request a secret** (ExternalSecret; value stays in Azure Key Vault) |
| Delivery | `poc-portal` workflow: type-check → build → Trivy scan before push → SBOM → cosign → digest PR; Argo CD deploys the Backstage Helm chart |
| Runtime security | PSS restricted namespace, non-root containers, NetworkPolicies, read-only Kubernetes access, secrets from the cloud vault via External Secrets |

```bash
cd poc && make secrets && make deploy && make verify
```

![Portal POC](diagrams/poc-architecture.png)

## 6. Documents

| Document | Contents |
|---|---|
| [docs/01-PORTAL-DESIGN.md](docs/01-PORTAL-DESIGN.md) | Architecture, components, plugins, catalog model, data flows, NFRs, decisions |
| [docs/02-PROJECT-PLAN.md](docs/02-PROJECT-PLAN.md) | Phases, timeline, team, RACI, KPIs, budget, risks, adoption plan |
| [docs/03-GOLDEN-PATHS-PROCESS-FLOWS.md](docs/03-GOLDEN-PATHS-PROCESS-FLOWS.md) | F1–F10 swimlanes + step tables |
| [docs/04-SECURITY-AND-GOVERNANCE.md](docs/04-SECURITY-AND-GOVERNANCE.md) | Threat model, identities, permissions, audit, DevSecOps for the portal itself, compliance |
| [examples/](examples/README.md) | Starter configuration |
| [diagrams/](diagrams/) | Architecture, lifecycle and ten golden-path swimlanes |

## 7. Sources

- ServiceNow: ~90% of the Fortune 500 use ServiceNow (as of May 2026) — [source](https://s205.q4cdn.com/916135447/files/doc_downloads/2026/07/Q2-2026-Fact-Sheet-final.pdf)
- GitHub Enterprise: Used by more than 90% of the Fortune 100 — [source](https://github.com/newsroom)
- Atlassian Jira / Confluence: Atlassian has 350,000+ customers including 80% of the Fortune 500 (Q2 FY26) — [source](https://www.atlassian.com/blog/announcements/shareholder-letter-q2fy26)
- HashiCorp Terraform / Vault (IBM): HashiCorp served 85% of Fortune 500 companies at the time of the IBM acquisition — [source](https://www.itpro.com/uk/business/acquisition/ibm-hashicorp-acquisition-complete)
- Splunk (Cisco): 92 of the Fortune 100 were Splunk clients (2020); acquired by Cisco in March 2024 — [source](https://wikipedia.com/wiki/Splunk)
- CrowdStrike Falcon: 74,000+ organisations including 62% of the Fortune 500 — [source](https://www.scawardseurope.com/finalists/crowdstrike-18a)
- Wiz (Google): The cloud security platform behind 65% of the Fortune 100 — [source](https://www.wiz.io/customers)
- PagerDuty: Used by approximately two-thirds of the Fortune 100 and nearly half of the Fortune 500 — [source](https://pulse2.com/pagerduty-arr-crosses-500-million-as-free-cash-flow-reaches-32-8-million-and-gaap-profitability-streak-hits-five-quarters/)
- Datadog: 48% of the Fortune 500 were Datadog customers as of December 2025 — [source](https://www.builtinchicago.org/company/datadog/faq/stability-growth)
- Backstage (CNCF): Used by 3,400+ organisations, 89% share among IDP frameworks (Jan 2026) — [source](https://roadie.io/backstage-spotify/)
- Okta: Among Okta's Fortune 500 customers, Microsoft 365 is the most popular app and Salesforce second (Businesses at Work 2024) — [source](https://www.okta.com/sites/default/files/2024-04/Okta-2024_Businesses_at_Work.pdf)

> Product names are trademarks of their owners. Substitute equivalents your organisation already licenses; keep the same controls.
