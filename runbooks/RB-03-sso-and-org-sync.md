# RB-03 · SSO with Microsoft Entra ID and organisation sync

| | |
|---|---|
| **Portal** | Azure Self-Service Portal |
| **Owner** | Platform engineers + identity team |
| **Duration** | 3 days |

## Prerequisites

- RB-01 identity prerequisites.

## Procedure

1. **Entra app registration:** redirect `https://portal.<domain>/api/auth/microsoft/handler/frame`; *Assignment required*; assign `portal-users`;
   Microsoft Graph application permissions `User.Read.All`, `GroupMember.Read.All` (admin consent recorded).
2. **Backstage auth:** `microsoft` provider, sign-in resolver `userIdMatchingUserEntityAnnotation`.
3. **Org sync:** `@backstage/plugin-catalog-backend-module-msgraph` — users and `team-*` groups hourly.
4. **Conditional Access:** MFA, compliant device, sign-in risk; PIM for `portal-admins`.

## Verification

Assigned user signs in; unassigned user is refused; user's groups appear in the catalog within an hour; admin features need JIT elevation.

## Evidence

PRs and approvals, pipeline/Terraform logs, verification output, change record (ServiceNow).
