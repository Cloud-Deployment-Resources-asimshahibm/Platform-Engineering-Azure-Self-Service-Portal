# RB-11 · Backup, restore and DR

| | |
|---|---|
| **Portal** | Azure Self-Service Portal |
| **Owner** | SRE |
| **Duration** | Quarterly test |

## Prerequisites

- RB-02 complete.

## Procedure

1. **Database:** Azure Database for PostgreSQL – Flexible Server automated backups + PITR; cross-region copy for DR.
2. **Config and catalog:** in Git (rebuildable). TechDocs re-publishable from CI; Azure Blob Storage versioning + replication.
3. **DR:** deploy the portal in the DR cluster via Argo CD; restore DB in the DR region; switch DNS/edge origin.
4. **While the portal is down:** all golden paths remain possible directly in GitHub / HCP Terraform / ServiceNow with the same controls (fallback page in TechDocs).
5. **Test:** quarterly restore; measure RTO/RPO against design §5.

## Evidence

PRs and approvals, pipeline/Terraform logs, verification output, change record (ServiceNow).
