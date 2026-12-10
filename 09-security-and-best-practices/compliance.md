# Compliance

Compliance means documented controls, evidence, access restrictions, change review, monitoring, retention, incident response, and accountable owners. Terraform is one control implementation mechanism; it does not certify an AWS account or workload.

## Control mapping

Map organization requirements to implementation and evidence:

- **Preventive:** Organizations SCP, permission boundaries, IAM policies, public access blocks, encryption defaults, TLS policy.
- **Detective:** AWS Config rules, CloudTrail, Security Hub, IAM Access Analyzer, AWS GuardDuty, VPC Flow Logs.
- **Corrective:** approved remediation runbooks, automation with bounded permissions, incident and recovery.
- **Administrative:** change approval, access review, training, exception register, policy owner.

```hcl
resource "aws_s3_bucket_public_access_block" "state" {
  bucket                  = aws_s3_bucket.terraform_state.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}
```

The control name and evidence are separate: the Terraform resource is the implemented control, AWS configuration/plan data is evidence, and the risk owner accepts residual exceptions.

## Evidence and retention

Protect and retain:

- Approved Terraform plans and change tickets.
- Git commits and pull-request approvals.
- Lock files and policy results.
- IAM access reviews.
- CloudTrail events and AWS Config history.
- State/access logs.
- KMS key activity.
- Vulnerability and dependency scans.
- Backup/restore test records.
- Incident and exception records.

Retention is usually both a security and legal requirement. Do not extend log retention simply to make evidence available; record the approved schedule and deletion process.

## Separation and exception

Use account/OU separation, environment deployment roles, and separate state. An emergency exception must identify risk, scope, approver, implementation, compensating control, expiry, and remediation ticket.

## Audit scope

Compliance frameworks may require encryption, MFA, key management, software integrity, network segmentation, logging, privacy, or data residency. Determine the account/region, service scope, shared responsibility, and evidence source. AWS service certifications do not transfer responsibilities for IAM, configuration, application security, or data handling.

**Cost and cleanup:** AWS Config, CloudTrail, Security Hub, GuardDuty, logs, storage, scans, snapshots, and third-party audit tooling can incur cost. Use agreed retention and delete test evidence/accounts only after the legal/audit owner approves.

**References:** [AWS compliance programs](https://aws.amazon.com/compliance/programs/), [Shared Responsibility Model](https://aws.amazon.com/compliance/shared-responsibility-model/), [AWS Artifact](https://aws.amazon.com/artifact/), [AWS Security Hub](https://docs.aws.amazon.com/securityhub/latest/userguide/what-is-securityhub.html), [AWS Config](https://docs.aws.amazon.com/config/latest/developerguide/WhatIsConfig.html).
