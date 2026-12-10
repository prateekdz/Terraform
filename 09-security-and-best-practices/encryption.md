# Encryption

Encryption protects data at rest and in transit, but key policy, IAM, network boundaries, certificate validation, backup scope, and deletion policy determine overall security.

## At rest

Enable encryption on S3, EBS, RDS, DynamoDB, EFS, EKS secrets, log groups, snapshots, state, and backups. Use AWS KMS with AWS managed or customer managed keys based on ownership and separation requirements.

Example for a customer-managed key:

```hcl
data "aws_caller_identity" "current" {}

resource "aws_kms_key" "application" {
  description         = "Application data encryption"
  enable_key_rotation = true

  tags = { Purpose = "application-data" }
}

resource "aws_kms_alias" "application" {
  name          = "alias/learning-application"
  target_key_id = aws_kms_key.application.key_id
}
```

The key policy must allow authorized key administration and AWS service use. Terraform's caller needs narrow KMS permissions to create, schedule deletion, or attach resources. Use a key for each security/tenant boundary where operational separation justifies it.

## In transit

Use TLS for public and internal application endpoints, validate certificates, pin supported protocol versions and cipher policies, and disable plaintext endpoints. Route 53 DNS does not itself encrypt application traffic. PrivateLink and VPC endpoints reduce internet exposure but do not replace TLS or identity.

Configure ALB TLS policies and ACM certificates; keep application backend TLS where the threat model includes the internal network or network-node compromise.

## State and secrets

Encrypt state and state backups with the backend and KMS. Mark sensitive values but do not treat this as encryption. Encrypt state in S3 and lock it using supported native S3 locking or a locking table where required by the backend design.

Protect secrets separately from the application KMS key if role separation or audit requirements need it.

## Key lifecycle

Define:

- Key owner and approvers.
- Multi-account key policy access.
- Automatic key rotation and rotation monitoring.
- AWS service grants.
- Emergency disable/revoke procedure.
- Scheduled deletion window and pre-deletion backup.
- Recovery requirements and test restores.

Disabling or deleting a key can make data unreadable. Terraform should not schedule key deletion against an unknown production key.

**Cost and cleanup:** Customer-managed KMS keys, requests, encrypted service operations, CloudHSM, ACM private CA, cross-region replication, and backups can be charged. Delete test aliases and keys only after confirming no ciphertext dependencies and the required AWS recovery period.

**References:** [AWS KMS](https://docs.aws.amazon.com/kms/latest/developerguide/overview.html), [Key policies](https://docs.aws.amazon.com/kms/latest/developerguide/key-policies.html), [TLS at AWS](https://docs.aws.amazon.com/elasticloadbalancing/latest/application/https-listener-certificates.html), [Encrypting state](https://developer.hashicorp.com/terraform/language/state/sensitive-data).
