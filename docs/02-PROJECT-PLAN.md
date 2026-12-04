# Project Plan — Azure Self-Service Portal

| | |
|---|---|
| **Duration** | 20 weeks to GA, then run as a product |
| **Depends on** | [Azure Developer Platform](https://github.com/Cloud-Deployment-Resources-asimshahibm/Platform-Engineering-Azure-Developer-Platform) phases 1–3 (landing zone, CI/CD, runtime) |
| **Team** | Product manager, 4 platform engineers (TypeScript/Backstage), 1 SRE, 0.5 security engineer, 0.5 technical writer, ServiceNow engineer (part-time) |

## 1. KPIs

| KPI | Target (3 months after GA) |
|---|---|
| Time to first deploy for a new service | < 1 day |
| Team onboarding lead time | < 1 working day |
| Golden-path adoption (new services from templates) | ≥ 80 % |
| Ticket deflection (requests via portal) | ≥ 60 % |
| Catalog completeness (owner, docs, on-call, CMDB link) | 100 % of prod services |
| Weekly active users / engineers | ≥ 60 % |
| Portal SLO | 99.9 % |
| DevEx survey "the portal helps me ship" | ≥ 4 / 5 |

## 2. Phases

| Phase | Weeks | Scope | Exit criteria |
|---|---|---|---|
| **0 Discovery** | 1–3 | Interviews, journey maps, ticket analysis (top request types), KPI baselines, golden-path prioritisation, plugin selection | Backlog + ADRs approved |
| **1 Foundation** | 4–8 | RB-01–RB-05: infrastructure, SSO, org sync, portal build and deploy, catalog import of top services, TechDocs | Portal live read-only; security review passed |
| **2 Golden paths I** | 9–13 | RB-06–RB-07: integrations; F2 new service, F4 preview env, F6 release with ServiceNow, F8 register existing | 3 pilot teams ship through the portal |
| **3 Golden paths II** | 14–17 | RB-08–RB-09: permissions; F1 onboarding, F3 resources, F5 secrets, F7 access, F9 exceptions, F10 decommission | Governance flows approved by security and CAB |
| **4 Scale & GA** | 18–20 | RB-10–RB-12: upgrades, DR, incident runbooks; scorecards; training; GA | GA checklist complete |

## 3. RACI

| Activity | Product manager | Portal engineers | Security | SRE | ITSM | Team leads |
|---|---|---|---|---|---|---|
| Roadmap and prioritisation | A | C | C | C | C | C |
| Portal build and operations | I | R | C | A | I | I |
| Templates (golden paths) | A | R | C | C | C | C |
| Permission policy | C | R | A | I | I | I |
| ServiceNow integration | C | R | I | I | A | I |
| Adoption and training | A | R | I | I | I | C |

## 4. Adoption plan

1. **Pilot (phase 2):** 3 teams, weekly feedback, success stories.
2. **Waves:** 5–10 teams every two weeks after GA; onboarding session + office hours.
3. **Champions:** one per department; champions channel; template contributions welcome.
4. **Communications:** changelog in TechDocs, monthly demo, portal banner for new golden paths.
5. **Measure:** usage analytics, template run success rate, survey; act on the bottom three pain points each quarter.

## 5. Risks

| Risk | Mitigation |
|---|---|
| Low adoption ("another tool") | Start from top ticket types; make golden paths faster than the manual route; measure and iterate |
| Backstage upgrade effort | Monthly upgrades, minimal forks, staging portal, Renovate |
| Template sprawl / drift | Template ownership, versioning, tests, upgrade campaigns |
| Over-privileged integrations | User-token templates, read-only integrations, quarterly permission review |
| Catalog decay | Ownership required by CI and scorecards; orphan reports |

## 6. Budget (indicative)

Engineering effort (~7 FTE for 20 weeks, then ~3–4 FTE to run); hosting (small: a few pods, a database, storage); licences
mostly existing (GitHub, ServiceNow, Datadog, PagerDuty). Consider managed Backstage if the team is smaller than 3 engineers.
