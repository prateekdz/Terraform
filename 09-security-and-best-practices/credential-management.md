# Credential management

AWS credentials are authentication material, even if they are not user passwords. Protect them and prefer short-lived credentials from an approved identity system.

## Provider chain

The AWS SDK can discover credentials from IAM Identity Center, shared configuration/credentials, environment variables, ECS task roles, EC2 instance profiles, EKS workload identity, or AWS SSO. Terraform should not hardcode `access_key` or `secret_key` in provider blocks.

```hcl
provider "aws" {
  region = "us-east-2"
}
```

Configure the selected profile outside HCL or supply the profile through an approved execution environment. Use distinct AWS accounts or IAM Identity Center permission sets for learning, staging, and production.

## CI/CD

Use GitHub Actions OIDC, GitLab OIDC, AWS IAM Identity Center, or another federated workload identity instead of stored access keys. Restrict the token subject and audience and assume a deployment role for the target account.

For ECS, EC2, Lambda, or EKS, assign a task, instance, function, or pod role. The role must have a trust policy that names the service or workload identity and conditions to prevent role confusion.

Example trust policy must be environment-specific:

```json
{
  "Version": "2012-10-17",
  "Statement": [{
    "Effect": "Allow",
    "Principal": {"Federated": "arn:aws:iam::111122223333:oidc-provider/token.actions.githubusercontent.com"},
    "Action": "sts:AssumeRoleWithWebIdentity",
    "Condition": {
      "StringEquals": {
        "token.actions.githubusercontent.com:aud": "sts.amazonaws.com",
        "token.actions.githubusercontent.com:sub": "repo:example-org/example-repo:ref:refs/heads/main"
      }
    }
  }]
}
```

The ARN and subject are placeholders. Verify OIDC thumbprint/provider configuration and token claims for the actual CI system.

## Secret handling

Never put credentials in:

- Terraform resource/provider blocks.
- `.tfvars` or variable defaults.
- shell history or command output.
- plan/state files.
- Docker layers or CI logs.
- source control or issue attachments.

Use a secret manager or CI secret store, mask output, and disable debug logging for identity and secret data. If a key is exposed, disable/delete it and audit CloudTrail; assume it is compromised even if no known use is found.

## Rotation and break-glass

Use short sessions and automated federation. For unavoidable long-lived credentials, maintain ownership, rotation, expiration, monitoring, and a revoked-credential runbook. Break-glass identities should be few, MFA-protected, separately monitored, and not used in normal automation.

**References:** [AWS SDK credentials](https://docs.aws.amazon.com/sdkref/latest/guide/creds-config-files.html), [IAM Identity Center](https://docs.aws.amazon.com/singlesignon/latest/userguide/what-is.html), [OIDC federation](https://docs.aws.amazon.com/IAM/latest/UserGuide/id_roles_providers_oidc.html), [AWS CloudTrail](https://docs.aws.amazon.com/awscloudtrail/latest/userguide/cloudtrail-user-guide.html).
