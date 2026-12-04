# RB-06 · Integrations

| | |
|---|---|
| **Portal** | Azure Self-Service Portal |
| **Owner** | Platform engineers |
| **Duration** | 2–3 weeks |

## Prerequisites

- RB-05 complete; tokens from RB-01.

## Procedure

| Integration | Setup | Annotation |
|---|---|---|
| GitHub (repos, Actions, security insights) | GitHub App + OAuth; `integrations.github` | `github.com/project-slug` |
| Kubernetes | `kubernetes.clusterLocatorMethods` with `authProvider: azure` (workload identity, read-only) | `backstage.io/kubernetes-id` |
| Argo CD | read-only account token, Argo CD plugin | `argocd/app-name` |
| HCP Terraform | custom scaffolder action calling the HCP Terraform API (no-code module runs / workspace vars) | — |
| ServiceNow | custom scaffolder actions (create change, create GRC exception) + entity card (incidents, changes) | `servicenow.com/ci-sys-id` |
| Datadog | Datadog plugin (dashboards, SLOs) | `datadoghq.com/dashboard-url` |
| PagerDuty | PagerDuty plugin (on-call, incidents, trigger) | `pagerduty.com/service-id` |
| SonarQube | SonarQube plugin | `sonarqube.org/project-key` |
| Snyk | Snyk plugin (community) | `snyk.io/org-name`, `snyk.io/targets` |
| Wiz | internal card (Wiz GraphQL API, read-only) | `wiz.io/project-id` |
| Jira / Confluence | Jira card; Confluence search collator | `jira/project-key` |
| Cost | OpenCost card; Cost Management + Billing (FOCUS exports deep links | `app-id` label |

For each: create the read-only token (RB-01), add to ExternalSecret, configure, add annotation to one pilot service, verify the card, roll out by template default.

## Evidence

PRs and approvals, pipeline/Terraform logs, verification output, change record (ServiceNow).
