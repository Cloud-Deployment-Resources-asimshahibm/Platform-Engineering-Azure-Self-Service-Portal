# RB-09 · Operating the golden paths F1–F10

| | |
|---|---|
| **Portal** | Azure Self-Service Portal |
| **Owner** | Platform team |
| **Duration** | Ongoing |

## Prerequisites

- Golden paths released (RB-07).

## Procedure

## Support model

| Tier | Who | How |
|---|---|---|
| L0 | Self-help | TechDocs, template help text, FAQ |
| L1 | Service desk | ServiceNow catalog item "Portal support" |
| L2 | Platform team (business hours; on-call for P1/P2) | `#platform-support`, PagerDuty |
| L3 | Vendors / Backstage community | Support contracts, GitHub issues |

## F1

**Onboard a product team** — requester: Engineering manager; approval: Platform team (CODEOWNERS); target: < 1 working day.

1. Requester runs the template; watches the run log; follows the links (PR / ticket / run).
2. Approver acts in the target system (GitHub review).
3. Platform monitors failed runs (Datadog monitor on scaffolder task failures) and fixes template defects within 1 working day.
4. Verification: Group entity + scorecard.

## F2

**Create a new service (golden path)** — requester: Developer; approval: Team lead merges deployment PR; target: < 1 hour to dev.

1. Requester runs the template; watches the run log; follows the links (PR / ticket / run).
2. Approver acts in the target system (GitHub).
3. Platform monitors failed runs (Datadog monitor on scaffolder task failures) and fixes template defects within 1 working day.
4. Verification: Service page + readiness score.

## F3

**Request a cloud resource** — requester: Developer; approval: Team lead (+ platform for prod / high cost); target: < 1 working day.

1. Requester runs the template; watches the run log; follows the links (PR / ticket / run).
2. Approver acts in the target system (GitHub).
3. Platform monitors failed runs (Datadog monitor on scaffolder task failures) and fixes template defects within 1 working day.
4. Verification: Credentials delivered, no secrets in Git.

## F4

**Create an ephemeral preview environment** — requester: Developer; approval: None (nonprod, time-boxed); target: < 15 minutes.

1. Requester runs the template; watches the run log; follows the links (PR / ticket / run).
2. Approver acts in the target system (none).
3. Platform monitors failed runs (Datadog monitor on scaffolder task failures) and fixes template defects within 1 working day.
4. Verification: Cleaned up.

## F5

**Request a secret path and rotate secrets** — requester: Developer; approval: Team lead for prod paths; target: < 1 hour.

1. Requester runs the template; watches the run log; follows the links (PR / ticket / run).
2. Approver acts in the target system (GitHub).
3. Platform monitors failed runs (Datadog monitor on scaffolder task failures) and fixes template defects within 1 working day.
4. Verification: Rotated, audited.

## F6

**Release to production with a ServiceNow change** — requester: Service owner; approval: Standard change auto-approved; normal change via CAB; target: Same day in window.

1. Requester runs the template; watches the run log; follows the links (PR / ticket / run).
2. Approver acts in the target system (ServiceNow).
3. Platform monitors failed runs (Datadog monitor on scaffolder task failures) and fixes template defects within 1 working day.
4. Verification: Closed change.

## F7

**Request access (just-in-time)** — requester: Any engineer; approval: Manager + resource owner; target: < 4 working hours.

1. Requester runs the template; watches the run log; follows the links (PR / ticket / run).
2. Approver acts in the target system (Microsoft Entra ID).
3. Platform monitors failed runs (Datadog monitor on scaffolder task failures) and fixes template defects within 1 working day.
4. Verification: Logged, reviewed quarterly.

## F8

**Register an existing (brownfield) service** — requester: Service owner; approval: None; target: < 1 day.

1. Requester runs the template; watches the run log; follows the links (PR / ticket / run).
2. Approver acts in the target system (none).
3. Platform monitors failed runs (Datadog monitor on scaffolder task failures) and fixes template defects within 1 working day.
4. Verification: Improvement backlog.

## F9

**Request a security exception (risk acceptance)** — requester: Service owner; approval: Security owner (CISO delegate for critical); target: < 3 working days.

1. Requester runs the template; watches the run log; follows the links (PR / ticket / run).
2. Approver acts in the target system (ServiceNow).
3. Platform monitors failed runs (Datadog monitor on scaffolder task failures) and fixes template defects within 1 working day.
4. Verification: Finding reopened at expiry.

## F10

**Decommission a service or offboard a team** — requester: Service owner; approval: Owner + platform; data owner for retention; target: < 2 working days.

1. Requester runs the template; watches the run log; follows the links (PR / ticket / run).
2. Approver acts in the target system (GitHub).
3. Platform monitors failed runs (Datadog monitor on scaffolder task failures) and fixes template defects within 1 working day.
4. Verification: Archived.

## Evidence

PRs and approvals, pipeline/Terraform logs, verification output, change record (ServiceNow).
