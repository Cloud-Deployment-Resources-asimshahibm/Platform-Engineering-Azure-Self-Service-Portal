# RB-05 · Software catalog, ownership model and TechDocs

| | |
|---|---|
| **Portal** | Azure Self-Service Portal |
| **Owner** | Platform engineers + team leads |
| **Duration** | 2 weeks |

## Prerequisites

- RB-04 complete; ownership data source agreed (ServiceNow CMDB / spreadsheet export).

## Procedure

1. **Model:** domains → systems → components/APIs/resources; groups from Microsoft Entra ID; see design §3.
2. **Bootstrap:** generate `catalog-info.yaml` PRs for the top services (script from CMDB export: owner group, system, app-id, ServiceNow CI);
   GitHub discovery for repos with topic `backstage`.
3. **Ownership rule:** CI check fails when `catalog-info.yaml` is missing or `spec.owner` is not an existing group.
4. **TechDocs:** `mkdocs.yml` in every repo; CI publishes with `techdocs-cli publish --publisher-type azureBlobStorage`;
   runbooks, ADRs and API docs live next to code.
5. **Scorecards:** owner, docs, on-call (PagerDuty id), SLO, CMDB link, SonarQube gate, no critical vulns, supported runtime version.

## Verification

Catalog coverage report: ≥ 95 % of prod services with owner + docs + on-call; orphan report empty.

## Evidence

PRs and approvals, pipeline/Terraform logs, verification output, change record (ServiceNow).
