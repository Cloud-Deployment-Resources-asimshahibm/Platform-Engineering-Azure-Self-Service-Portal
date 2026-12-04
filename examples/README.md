# Examples — starter configuration

| File | Purpose | Runbook |
|---|---|---|
| `app-config.production.yaml` | Backstage production config: SSO, GitHub, catalog providers, TechDocs, Kubernetes, Argo CD, integrations | RB-03, RB-04, RB-06 |
| `backstage-values.yaml` | Helm values (hardened pod, probes, workload identity) | RB-04 |
| `argocd-portal-app.yaml` | Argo CD Application for the portal | RB-04 |
| `templates/onboard-team/template.yaml` | F1 onboarding | RB-07, RB-09 |
| `templates/new-service/template.yaml` | F2 new service | RB-07, RB-09 |
| `templates/cloud-resource/template.yaml` | F3 database request through HCP Terraform | RB-07, RB-09 |
| `templates/release/template.yaml` | F6 release (re-verify → ServiceNow change → prod PR) | RB-07, RB-09 |
| `catalog/catalog-info.yaml` | Component with the required annotations and labels | RB-05 |
| `github/techdocs.yml` | Build and publish TechDocs in CI | RB-05 |

Pin every GitHub Action by commit SHA and every chart/package version in real use.
