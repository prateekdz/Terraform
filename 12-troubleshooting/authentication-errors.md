# Authentication and Authorization Errors

## Symptom: `Unauthorized`, `403`, `AccessDenied`, or credential absent

**Diagnostics**

- Confirm the target account/subscription/project.
- Confirm the identity actually assumed the intended role.
- Inspect `terraform init` backend and provider credentials separately.
- Check clock/time synchronization for signed OIDC/SAML requests.
- Check cloud audit logs for the exact denied action.

Do not dump environment variables or credential JSON into CI logs.

**AWS**

Verify target account and identity:

```bash
aws sts get-caller-identity
```

Common causes include a wrong OIDC subject/audience, missing `sts:AssumeRoleWithWebIdentity`, SCP/permission boundary, backend key policy, or expired session.

**Azure**

Verify tenant and subscription:

```bash
az account show --output table
```

Common causes include wrong tenant/subscription, workload identity federation mismatch, missing Azure RBAC role, service endpoint or management plane policy, or disabled provider registration.

**GCP**

Verify application credentials and project context:

```bash
gcloud config get-value project
gcloud auth list
```

Common causes include wrong WIF principal mapping, missing IAM role, organization policy, API not enabled, or service account impersonation restriction.

**Safe fixes**

1. Stop apply and confirm target scope.
2. Re-authenticate through the approved identity mechanism.
3. Add only the exact denied permission to the apply role, preferably action/resource scoped.
4. Add separate plan rights if plan is denied.
5. Re-run plan and then apply with approval.

Do not add `AdministratorAccess`, Owner, Editor, or wildcard infrastructure rights as a quick fix.

## Symptom: OIDC token exchange succeeds but provider rejects the role

**Diagnostics**

- Compare issuer URL, audience, subject, and repository/environment/ref claims.
- Confirm role trust is pinned to the intended branch or environment.
- Check that the job requested `id-token: write` or equivalent.
- Verify expiration and clock drift.

**Root causes**

- Pull request or fork requested a production identity.
- Claim names differ for GitHub, GitLab, Azure DevOps, or Jenkins.
- The trust policy allows too little or too much subject scope.
- The provider IAM binding or service connection points elsewhere.

**Prevention**

Use protected environments, exact branch/ref claims, separate plan/apply roles, and scheduled credential-less test exchanges. Never print token contents.

Reference: [AWS OIDC federation](https://docs.aws.amazon.com/IAM/latest/UserGuide/id_roles_providers_oidc.html), [Azure workload identity federation](https://learn.microsoft.com/en-us/entra/workload-id/workload-identity-federation), [Google WIF](https://cloud.google.com/iam/docs/workload-identity-federation).
