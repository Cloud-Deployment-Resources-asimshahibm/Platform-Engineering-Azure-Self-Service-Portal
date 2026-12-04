# RB-10 · Backstage upgrades and portal release management

| | |
|---|---|
| **Portal** | Azure Self-Service Portal |
| **Owner** | Platform engineers |
| **Duration** | Monthly |

## Prerequisites

- Staging portal.

## Procedure

1. Renovate PR for Backstage packages; `yarn backstage-cli versions:bump`; read release notes; fix breaking changes.
2. CI: type-check, tests, build, scans, signed image.
3. Deploy to staging; smoke test (sign-in, catalog, TechDocs, a dry-run template, Kubernetes/Argo CD cards).
4. Release to prod through F6 (standard change).
5. Rotate credentials per inventory (RB-01): OIDC secret 6 months, tokens 90 days, GitHub App key 12 months.

## Evidence

PRs and approvals, pipeline/Terraform logs, verification output, change record (ServiceNow).
