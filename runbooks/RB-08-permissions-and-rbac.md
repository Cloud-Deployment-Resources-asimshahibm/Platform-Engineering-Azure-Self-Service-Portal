# RB-08 · Permission policies and RBAC

| | |
|---|---|
| **Portal** | Azure Self-Service Portal |
| **Owner** | Platform engineers + security |
| **Duration** | 1 week |

## Prerequisites

- RB-03 org sync working.

## Procedure

1. **Policy module** (backend permission policy): allow read of catalog entities to all signed-in users except `data-class: restricted` (owners only);
   allow entity edit/unregister to owners; allow template execution by template `spec.owner` rules (e.g. platform templates only for `team-platform`);
   allow `catalog-entity.delete` to platform admins.
2. **Admin access** only through JIT group membership (RB-09 F7).
3. **Tests:** unit tests for the policy; integration test matrix (persona × action) in CI.
4. **Review:** quarterly with security.

## Evidence

PRs and approvals, pipeline/Terraform logs, verification output, change record (ServiceNow).
