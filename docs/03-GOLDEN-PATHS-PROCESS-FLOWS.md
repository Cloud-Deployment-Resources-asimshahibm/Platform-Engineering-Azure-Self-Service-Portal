# Golden Paths — Process Flows (Azure)

Ten golden paths, each with a swimlane diagram (numbered steps match the table), approvals, guardrails and target lead time.

![Lifecycle](../diagrams/ssp-e2e-lifecycle.png)

**Step kinds:** SELF-SERVICE (user acts) · APPROVAL (named human approves) · AUTOMATED (no human) · SECURITY GATE (blocks) · DETECT (finds and alerts).

---

## F1 · Onboard a product team

![F1](../diagrams/ssp-flow-f1-onboard-team.png)

**Trigger:** New team or product needs space on the platform. **Requester:** Engineering manager. **Approval:** Platform team (CODEOWNERS). **Target lead time:** < 1 working day.
**Operated by:** [RB-09](../runbooks/RB-09-operating-golden-paths.md#f1).

| # | Actor | Step | Tool | Output / evidence |
|---|---|---|---|---|
| 1 | Engineering manager | Open template — Onboard a product team | Backstage | Template run (audited) |
| 2 | Portal | Validate — Microsoft Entra ID group · cost centre · tier | JSON Schema + custom field validators | Validated request |
| 3 | Portal (as user) | PR: tenant file — tenants/<team>.yaml + tfvars | GitHub | PR |
| 4 | CI | CI checks — schema · OPA · plan | GitHub Actions, OPA, HCP Terraform | Checks + plan |
| 5 | Platform team | Platform review — quota tier · budget | GitHub review | Approval |
| 6 | HCP Terraform | Apply — subscriptions · budget · identities | HCP Terraform | Vended subscriptions, budgets, workload identities |
| 7 | Argo CD | Tenant config — ns · quota · RBAC · NetPol | Argo CD | Namespaces, quotas, AppProject |
| 8 | Integration | ServiceNow — assignment group · CMDB | ServiceNow API | Support group + business service |
| 9 | Integration | PagerDuty + Datadog — team · schedule · monitors | Terraform pagerduty/datadog providers | On-call team, Datadog team |
| 10 | Portal | Team in catalog — welcome page | Backstage catalog | Group entity + scorecard |

---

## F2 · Create a new service (golden path)

![F2](../diagrams/ssp-flow-f2-new-service.png)

**Trigger:** A team builds a new API, web app, worker or ML service. **Requester:** Developer. **Approval:** Team lead merges deployment PR. **Target lead time:** < 1 hour to dev.
**Operated by:** [RB-09](../runbooks/RB-09-operating-golden-paths.md#f2).

| # | Actor | Step | Tool | Output / evidence |
|---|---|---|---|---|
| 1 | Developer | Choose template — Java · Node · Python · Go | Backstage Software Templates | Template run |
| 2 | Portal | Scaffold — code · tests · Dockerfile · chart | fetch:template | Skeleton with platform defaults |
| 3 | Portal (as user) | Create repo — rulesets · CODEOWNERS | publish:github | Repository |
| 4 | CI | First CI — reusable gates | Reusable workflows | Scans, tests, signed image |
| 5 | Integration | Sonar + Snyk — projects created | SonarQube, Snyk APIs | Quality gate + SCA monitoring |
| 6 | Portal (as user) | GitOps PR — apps/<team>/<svc>/dev | publish:github:pull-request | Deployment PR |
| 7 | Team lead | Team lead merges — dev deploy | GitHub | Merge |
| 8 | Argo CD + Kyverno | Deploy dev — Argo CD · Kyverno verify | Azure Kubernetes Service (AKS) | Running, admitted workload |
| 9 | Integration | Observability — dashboard · SLO · monitors | Datadog | Dashboards and monitors |
| 10 | Portal | Catalog + scorecard — ready for prod? | Backstage | Service page + readiness score |

---

## F3 · Request a cloud resource

![F3](../diagrams/ssp-flow-f3-cloud-resource.png)

**Trigger:** Service needs a database, bucket/container, queue or cache. **Requester:** Developer. **Approval:** Team lead (+ platform for prod / high cost). **Target lead time:** < 1 working day.
**Operated by:** [RB-09](../runbooks/RB-09-operating-golden-paths.md#f3).

| # | Actor | Step | Tool | Output / evidence |
|---|---|---|---|---|
| 1 | Developer | Choose resource — Azure Database for PostgreSQL · Azure Blob Storage · queue | Backstage | Template run |
| 2 | Portal | Form — sizes · tier · data class | JSON Schema (enum SKUs) | Validated inputs |
| 3 | Portal (as user) | PR: module call — registry module vX | GitHub | PR |
| 4 | HCP Terraform | Plan + cost — speculative plan | HCP Terraform | Plan + cost estimate on PR |
| 5 | HCP Terraform | Policy — Sentinel/OPA · Checkov | Policy sets, run tasks | Pass / fail |
| 6 | Approvers | Approve — lead · platform if prod | GitHub | Approval |
| 7 | HCP Terraform | Apply — dynamic credentials | HCP Terraform | Resource created |
| 8 | Azure | Cloud guardrails — policy · posture scan | Azure Policy | Compliant resource |
| 9 | Argo CD | Wire to service — ExternalSecret · identity | External Secrets | Credentials delivered, no secrets in Git |

---

## F4 · Create an ephemeral preview environment

![F4](../diagrams/ssp-flow-f4-preview-environment.png)

**Trigger:** Test a pull request in an isolated environment. **Requester:** Developer. **Approval:** None (nonprod, time-boxed). **Target lead time:** < 15 minutes.
**Operated by:** [RB-09](../runbooks/RB-09-operating-golden-paths.md#f4).

| # | Actor | Step | Tool | Output / evidence |
|---|---|---|---|---|
| 1 | Developer | Label PR — preview | GitHub | Label |
| 2 | CI | Build + scan — same gates | Reusable workflows | Signed image |
| 3 | Argo CD | Preview app — ApplicationSet PR generator | PR generator | Namespace pr-<n> |
| 4 | Kyverno | Admission — signature · quotas | Kyverno | Admitted |
| 5 | CI | DAST + e2e — ZAP · Playwright | OWASP ZAP | Results on PR |
| 6 | Portal | Link on PR + portal — URL · logs | Backstage | Preview link |
| 7 | Argo CD | Auto-delete — PR closed or 72 h | ApplicationSet | Cleaned up |

---

## F5 · Request a secret path and rotate secrets

![F5](../diagrams/ssp-flow-f5-secrets.png)

**Trigger:** Service needs credentials or an API key. **Requester:** Developer. **Approval:** Team lead for prod paths. **Target lead time:** < 1 hour.
**Operated by:** [RB-09](../runbooks/RB-09-operating-golden-paths.md#f5).

| # | Actor | Step | Tool | Output / evidence |
|---|---|---|---|---|
| 1 | Developer | Request secret path — service · env | Backstage | Template run |
| 2 | Portal (as user) | PR: Vault policy — kv/<team>/<env>/<svc> | GitHub + Terraform vault provider | PR |
| 3 | Team lead | Approve (prod) — team lead | GitHub | Approval |
| 4 | HCP Terraform | Policy + role — Microsoft Entra Workload ID auth | Vault | Scoped policy |
| 5 | Owner | Write value — UI / CLI, never Git | Vault UI | Secret stored |
| 6 | ESO | Sync — ExternalSecret | External Secrets Operator | K8s secret in namespace |
| 7 | Vault | Rotation — scheduled / on demand | Vault rotation | Rotated, audited |

---

## F6 · Release to production with a ServiceNow change

![F6](../diagrams/ssp-flow-f6-release-to-prod.png)

**Trigger:** Promote a tested version to production. **Requester:** Service owner. **Approval:** Standard change auto-approved; normal change via CAB. **Target lead time:** Same day in window.
**Operated by:** [RB-09](../runbooks/RB-09-operating-golden-paths.md#f6).

| # | Actor | Step | Tool | Output / evidence |
|---|---|---|---|---|
| 1 | Service owner | Release — version · notes | Backstage | Template run |
| 2 | CI | Re-verify — signature · provenance · CVE | cosign, attestations, Trivy | Verification report |
| 3 | CI | Change request — evidence attached | ServiceNow DevOps Change | CHG record |
| 4 | Change manager / CAB | Approve — standard / CAB | ServiceNow | Approved change |
| 5 | CI | Prod PR merged — same digest | GitHub | Prod values updated |
| 6 | Argo CD | Canary — Argo Rollouts | Argo Rollouts | Progressive rollout |
| 7 | Argo Rollouts | SLO analysis — auto-rollback | Datadog | Promoted or rolled back |
| 8 | CI | Close change — CMDB updated | ServiceNow | Closed change |

---

## F7 · Request access (just-in-time)

![F7](../diagrams/ssp-flow-f7-access-request.png)

**Trigger:** Someone needs team membership, prod read or temporary admin. **Requester:** Any engineer. **Approval:** Manager + resource owner. **Target lead time:** < 4 working hours.
**Operated by:** [RB-09](../runbooks/RB-09-operating-golden-paths.md#f7).

| # | Actor | Step | Tool | Output / evidence |
|---|---|---|---|---|
| 1 | Engineer | Request access — role · duration · reason | Backstage access page | Request |
| 2 | Portal | Hand off — Entra Privileged Identity Management | Microsoft Entra ID | Access request |
| 3 | Microsoft Entra ID | Policy check — eligibility · SoD | Governance policy | Eligible / denied |
| 4 | Approvers | Approve — manager → owner | Microsoft Entra ID | Approval |
| 5 | Microsoft Entra ID | Grant — time-bound group | Microsoft Entra ID | Membership with expiry |
| 6 | Azure | Azure + K8s access — via groups | Microsoft Entra ID | Effective access |
| 7 | Security | Audit — SIEM · review | Microsoft Sentinel | Logged, reviewed quarterly |

---

## F8 · Register an existing (brownfield) service

![F8](../diagrams/ssp-flow-f8-register-existing.png)

**Trigger:** Bring an existing application into the catalog and onto the paved road. **Requester:** Service owner. **Approval:** None. **Target lead time:** < 1 day.
**Operated by:** [RB-09](../runbooks/RB-09-operating-golden-paths.md#f8).

| # | Actor | Step | Tool | Output / evidence |
|---|---|---|---|---|
| 1 | Service owner | Register — repo URL | Backstage | Template run |
| 2 | Portal | Generate entity — catalog-info.yaml | Scaffolder | PR with catalog-info |
| 3 | Portal (as user) | PR — + CI caller workflow | GitHub | PR |
| 4 | CI | First gates — baseline findings | Reusable workflows | Baseline report |
| 5 | Integration | Link CMDB — business service | ServiceNow | CI relationship |
| 6 | Portal | Scorecard — gap list → Jira | Backstage + Jira | Improvement backlog |

---

## F9 · Request a security exception (risk acceptance)

![F9](../diagrams/ssp-flow-f9-security-exception.png)

**Trigger:** A finding cannot be fixed within SLA. **Requester:** Service owner. **Approval:** Security owner (CISO delegate for critical). **Target lead time:** < 3 working days.
**Operated by:** [RB-09](../runbooks/RB-09-operating-golden-paths.md#f9).

| # | Actor | Step | Tool | Output / evidence |
|---|---|---|---|---|
| 1 | Service owner | Request — finding · reason · controls | Backstage | Template run |
| 2 | Portal | GRC record — risk acceptance | ServiceNow GRC / VR | Exception record |
| 3 | Security | Assess — exposure · compensating | ServiceNow | Decision |
| 4 | Portal (as user) | Ignore entry — expiry + ticket id | GitHub | .trivyignore / Snyk policy PR |
| 5 | Scanner | Expiry — ≤ 90 days → reopen | Wiz / Snyk / Trivy | Finding reopened at expiry |

---

## F10 · Decommission a service or offboard a team

![F10](../diagrams/ssp-flow-f10-decommission.png)

**Trigger:** Service retired or team dissolved. **Requester:** Service owner. **Approval:** Owner + platform; data owner for retention. **Target lead time:** < 2 working days.
**Operated by:** [RB-09](../runbooks/RB-09-operating-golden-paths.md#f10).

| # | Actor | Step | Tool | Output / evidence |
|---|---|---|---|---|
| 1 | Owner | Request — service / team | Backstage | Template run |
| 2 | Portal | Pre-checks — no dependants · retention | Catalog relations | Check report |
| 3 | Portal (as user) | Removal PR — GitOps · tfvars | GitHub | PR |
| 4 | Approvers | Approve — owner · platform · data | GitHub | Approval |
| 5 | Argo CD | Prune — workloads · namespaces | Argo CD | Removed |
| 6 | HCP Terraform | Destroy — soft-delete / retain | HCP Terraform | Resources removed |
| 7 | Integration | Retire CI — CMDB · on-call | ServiceNow, PagerDuty | Retired records |
| 8 | Portal | Archive repo — cost close-out | GitHub | Archived |
