# Portal Design — Azure Self-Service Portal

## 1. Architecture

![Architecture](../diagrams/ssp-architecture.png)

| Component | Choice | Notes |
|---|---|---|
| Framework | Backstage (current release, new backend + frontend systems) | App in `portal/`; plugins pinned; monthly upgrades (RB-10) |
| Hosting | Azure Kubernetes Service (AKS), dedicated namespace on the platform cluster (prod) + staging portal | 3 replicas across zones, PDB, HPA |
| Database | Azure Database for PostgreSQL – Flexible Server | Private endpoint, CMK encryption, PITR; dedicated database `backstage` |
| Cache | Azure Managed Redis (optional) | Shared cache across replicas |
| Ingress | Azure Front Door Premium + WAF policy (or Application Gateway WAF_v2 / Application Gateway for Containers) | Host `portal.<domain>`, TLS, WAF managed rules, rate limit |
| Identity | Microsoft Entra ID (OIDC) | Sign-in resolver on user id / email; org sync hourly |
| Secrets | Azure Key Vault or Vault via External Secrets + Microsoft Entra Workload ID | No secrets in config or Git |
| TechDocs | Built in CI (`techdocs-cli`), published to Azure Blob Storage | Portal reads with workload identity |
| Search | Postgres search engine (or OpenSearch / Elasticsearch at > 10k documents) | |
| Telemetry | OpenTelemetry → Datadog; audit events → Microsoft Sentinel | |

## 2. Plugins

| Purpose | Plugin (examples) |
|---|---|
| Catalog providers | GitHub discovery, Microsoft Graph org, Azure resources (community) |
| Scaffolder actions | GitHub (`publish:github`, `publish:github:pull-request`, `github:actions:dispatch`), HCP Terraform (community / custom action), ServiceNow (custom action), HTTP request |
| Runtime | Kubernetes, Argo CD |
| CI | GitHub Actions |
| Quality & security | SonarQube, Snyk (community), Wiz (custom card), Security Insights (Dependabot / code scanning) |
| Operations | Datadog, PagerDuty, ServiceNow (incidents/changes via custom card or community plugin) |
| Planning & docs | Jira, Confluence (search collator), TechDocs |
| Cost | OpenCost card; Cost Management + Billing (FOCUS exports links |
| Engagement | Scorecards / Tech Insights, notifications, signals |

Prefer community plugins with active maintenance; wrap vendor APIs in small internal plugins where none exists.

## 3. Catalog model

| Kind | Source | Example |
|---|---|---|
| Domain / System | `catalog/` repo | `payments` / `payments-core` |
| Component (service, website, library, ml-model) | `catalog-info.yaml` in each repo, GitHub discovery | `payments-api` |
| API | OpenAPI / AsyncAPI in repo | `payments-api-v2` |
| Resource | Terraform outputs → generated entities | `payments-db-prod` |
| Group / User | Microsoft Entra ID | `team-payments` |
| Template | `portal/templates/*` | `new-service-java` |

Required annotations: `github.com/project-slug`, `backstage.io/techdocs-ref`, `backstage.io/kubernetes-id`, `argocd/app-name`,
`datadoghq.com/dashboard-url`, `pagerduty.com/service-id`, `sonarqube.org/project-key`, `servicenow.com/ci-sys-id`, plus labels
`app-id`, `cost-center`, `data-class`. Scorecards check them.

## 4. Data flows

- **Write path:** user → template → GitHub (as user via OAuth) / HCP Terraform API (team token scoped to project) / ServiceNow
  API (integration user with least privilege) → reviewed and executed by those systems. The portal never calls Azure write APIs.
- **Read path:** read-only identities for Kubernetes (Microsoft Entra Workload ID + Azure RBAC Reader role), Argo CD (readonly account), Datadog
  (read-only API/app key), PagerDuty (read-only key), SonarQube/Snyk/Wiz (read tokens).

## 5. Non-functional requirements

| NFR | Target |
|---|---|
| Availability | 99.9 % monthly (business hours 99.95 %) |
| Latency | p95 page load < 2.5 s; template run start < 5 s |
| Scale | 5,000 users, 20,000 entities, 500 template runs/day |
| RPO / RTO | 15 min / 4 h (catalog re-ingests from Git; DB holds task history, settings) |
| Audit retention | 1 year hot, 7 years archive |

## 6. Decisions

| # | Decision | Alternatives |
|---|---|---|
| 1 | Self-hosted Backstage | Spotify Portal / Roadie (managed Backstage), Port, Cortex |
| 2 | Templates act as the user (OAuth) | Shared GitHub App with broad write rights (rejected: weak attribution) |
| 3 | GitOps / Terraform as the only write path | Direct cloud API calls from the portal (rejected: bypasses review and policy) |
| 4 | TechDocs built in CI | Built in the portal pod (rejected: larger attack surface) |
