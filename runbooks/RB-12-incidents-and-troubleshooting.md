# RB-12 · Incidents, security events and troubleshooting

| | |
|---|---|
| **Portal** | Azure Self-Service Portal |
| **Owner** | Platform on-call |
| **Duration** | — |

## Prerequisites

- PagerDuty service `self-service-portal`.

## Procedure

| Symptom | Likely cause | Fix |
|---|---|---|
| Sign-in fails | Redirect URI / client secret expired | Check IdP app config; rotate secret (RB-10) |
| User has no groups | Org sync failure | Provider logs; Graph/Okta token permissions |
| Kubernetes card 401/403 | Workload identity or RBAC | SA annotation, federation, read-only binding |
| Template fails at GitHub step | User token expired / no repo rights | Reconnect GitHub; check org permissions |
| Template fails at Terraform step | Team token / workspace permissions | Token scope, project access |
| ServiceNow step fails | Integration user role / API limit | Roles; retry; ServiceNow status |
| TechDocs missing | CI publish step not run | Re-run docs workflow |
| 5xx at the edge | Pods not ready / DB | Readiness, DB connectivity, recent deploy → rollback |

**Security event (suspected portal compromise):** scale portal to zero; revoke OAuth grants, rotate all integration tokens;
query audit events in Microsoft Sentinel for template runs; review and revert changes (PRs, Terraform runs, changes); rebuild
from a known-good commit; post-incident review.

## Evidence

PRs and approvals, pipeline/Terraform logs, verification output, change record (ServiceNow).
