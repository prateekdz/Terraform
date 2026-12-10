# Secrets management

Secrets include database passwords, API keys, signing keys, certificates, and tokens. They should be generated or centrally stored, access-controlled, short-lived where possible, rotated, audited, and excluded from Terraform configuration, state, logs, plans, and source control.

Terraform CLI 1.17.3 and AWS provider `~> 6.0` can retrieve or manage secrets, but not every secret should be created in Terraform state. Prefer workload identity and AWS-managed secret rotation.

```hcl
data "aws_secretsmanager_secret" "database" {
  name = "prod/app/database"
}

data "aws_secretsmanager_secret_version" "database" {
  secret_id = data.aws_secretsmanager_secret.database.id
}

locals {
  database_config = jsondecode(data.aws_secretsmanager_secret_version.database.secret_string)
}
```

The data source may place the secret value into state or plan data. Mark derived outputs `sensitive = true`, but understand that sensitivity hides CLI display and does not encrypt state or secure logs. Avoid writing the secret to state by using runtime retrieval from the application or ECS task rather than a Terraform-local `jsondecode`.

## AWS services

- AWS Secrets Manager: managed rotation, resource policy, audit, and cross-service integrations for supported databases.
- AWS Systems Manager Parameter Store: configuration and secrets with encryption and IAM; account for advanced tier and throughput charges.
- Amazon RDS-managed master credentials: provider-created secret and rotation integration for supported engines.
- AWS KMS: encryption key management, not a direct application secret store.

## Rotation

Define consumers, owners, rotation intervals, overlap, failure handling, and testing. Applications should handle connection replacement and read fresh secret versions on defined cache/refresh boundaries. A rotated secret with stale application credentials is an availability incident.

## IAM

Grant `secretsmanager:GetSecretValue` only for exact secret ARNs and, where supported, scoped encryption/role conditions. Do not grant wildcard actions and resources. A caller that creates a secret and passes a role has to satisfy separate permissions.

**Encrypted state and logs:** Store Terraform state in an encrypted S3 backend with S3 bucket encryption and bucket policies, use locking, restrict Get/List permissions, enable access logging or CloudTrail, and protect plan files. CloudWatch and application logs need retention and redaction.

**Cost and cleanup:** Secrets Manager, Parameter Store advanced features, KMS, CloudWatch, replication, and API calls can be charged. Delete test secrets through AWS/retention rules only after confirming no consumer; schedule a secret-deletion recovery window and remove IAM references.

**References:** [Secrets Manager](https://docs.aws.amazon.com/secretsmanager/latest/userguide/intro.html), [Best practices](https://docs.aws.amazon.com/secretsmanager/latest/userguide/best-practices.html), [Systems Manager Parameter Store](https://docs.aws.amazon.com/systems-manager/latest/userguide/systems-manager-parameter-store.html), [Terraform state security](https://developer.hashicorp.com/terraform/language/state/sensitive-data).
