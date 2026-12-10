# Sensitive data

Sensitive data is not only passwords. It includes personal data, customer identifiers, secrets, tokens, private keys, IP logs, financial records, source data, and operational metadata. Terraform configuration and state are infrastructure records and may inadvertently contain this data.

## Terraform sensitivity

Mark secret outputs explicitly and avoid passing secrets through inputs when a runtime API can retrieve them:

```hcl
variable "database_password" {
  type      = string
  sensitive = true

  validation {
    condition     = length(var.database_password) >= 20
    error_message = "Use a generated password of at least 20 characters."
  }
}

output "database_endpoint" {
  value     = aws_db_instance.main.address
  sensitive = false
}
```

Setting `sensitive = true` hides a value in many CLI views. It does not encrypt state, plan files, logs, module internals, or downstream provider data. Terraform state can contain unmarked provider-derived values, and outputs marked sensitive can still be accessible to users with state read permission.

## Minimize collection

- Generate credentials outside normal application configuration.
- Retrieve secrets at runtime with IAM and Secrets Manager/Parameter Store.
- Redact tokens and personal data from logs and traces.
- Avoid object metadata containing customer identifiers.
- Separate test data from production data and syntheticize exports.
- Encrypt retained logs and backups with appropriate KMS keys.
- Define purpose, legal retention, deletion, and recovery policy.

## State and plans

Use a private, versioned, encrypted remote backend with least-privilege access and state locking. Deny public access and require MFA where organization policy allows. Enable access logs and CloudTrail for backend operations, protect backups and snapshots, and scrub old state artifacts according to a verified retention schedule.

Do not send `terraform show`, `terraform state pull`, or plan JSON to issue trackers or chat. If access is necessary for support, use controlled data export and redaction.

## Application controls

Use TLS, encryption at rest, field-level encryption if required, key separation, access audit, tenant isolation, deletion workflows, and DLP or compliance controls. Mask data for operators unless access is justified and audited.

**Cost and cleanup:** Security logging, retention, DLP, encryption keys, backups, and sensitive analytics can be billable. Delete test datasets, log streams, snapshots, exports, and backups after documented retention, but preserve required legal/audit evidence.

**References:** [Terraform sensitive variables](https://developer.hashicorp.com/terraform/language/values/variables#suppressing-values-in-cli-output), [S3 encryption](https://docs.aws.amazon.com/AmazonS3/latest/userguide/UsingEncryption.html), [AWS KMS](https://docs.aws.amazon.com/kms/latest/developerguide/overview.html), [AWS privacy resources](https://aws.amazon.com/compliance/data-privacy/).
