# RB-07 · Golden-path template lifecycle

| | |
|---|---|
| **Portal** | Azure Self-Service Portal |
| **Owner** | Template owners |
| **Duration** | Ongoing |

## Prerequisites

- RB-06 complete for the integrations the template uses.

## Procedure

1. **Design:** problem statement from ticket analysis; owner; inputs (JSON Schema with enums/patterns, no free-form shell); outputs (PR, links); approvals are in target systems.
2. **Build:** `template.yaml` + `skeleton/`; skeleton calls the platform's reusable workflows; secure defaults (non-root, OTel, TechDocs, catalog-info).
3. **Test:** CI dry-run via the scaffolder dry-run API; generated repo passes all gates; e2e in staging portal creates a real repo in a sandbox org and deletes it.
4. **Release:** semantic version in `metadata.annotations`; changelog in TechDocs; staged rollout (staging portal → prod).
5. **Upgrade campaigns:** for skeleton changes, open PRs to generated repos (Renovate / custom bot) to keep them on the paved road.
6. **Retire:** deprecate with banner and replacement; remove after 90 days.

## Evidence

PRs and approvals, pipeline/Terraform logs, verification output, change record (ServiceNow).
