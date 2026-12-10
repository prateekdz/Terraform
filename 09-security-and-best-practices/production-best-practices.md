# Production best practices

Production Terraform should emphasize isolation, repeatability, review, least privilege, protected state, encrypted logs/data, availability, recovery, and explicit cost/cleanup.

## Environment design

- Use separate AWS accounts or strong organizational boundaries for production.
- Split long-lived stacks into networks, platform, applications, data, and observability.
- Keep state per stack and lock it.
- Use immutable provider/module versions and committed lock files.
- Keep approved backend configuration outside application variables.
- Separate Terraform deploy roles and workload runtime roles.
- Use short-lived credentials and workload federation.

## CI/CD

```shell
terraform fmt -check -recursive
terraform init -lockfile=readonly
terraform validate
terraform test
terraform plan -out=tfplan
# Protected review and approval
terraform apply tfplan
```

The plan must show account, region, resource replacements, public exposure, IAM, encryption, retention, and cost risk. CI should apply exactly the reviewed plan and run with concurrency control. Protect plan/state logs and artifacts. Approval does not remove supply-chain or policy review.

## State and rollback

Remote state must be private, encrypted, versioned, locked, access-controlled, logged, and backed up according to its data classification. Sensitive values can remain in state. Never use workspaces as an authorization boundary.

Define a data/DR restore method before apply. Configuration rollback is not data rollback. Before a database, S3, encryption, or IAM change, verify backups, snapshots, key dependencies, and the rollback time.

## Security

- Use private subnets and narrowly sourced security groups.
- Enforce public access blocks and encryption.
- Keep databases and administrative endpoints private.
- Protect CloudTrail, Config, state, and logs from normal workload credentials.
- Add conditions, resource boundaries, and permission boundaries.
- Scope `iam:PassRole` to exact roles and `iam:PassedToService`.
- Separate trust policies from permission policies.
- Never use an unrestricted `Action=*`/`Resource=*` policy.

## Operations

Add metrics, alarms, dashboards, runbooks, access audits, log retention, backup tests, patching, failover tests, and incident ownership. Define RPO/RTO, maintenance, rate limits, data retention, and service quotas. Test changes in isolation before production.

## Cost and cleanup

Production can have continuous charges for compute, databases, NAT, load balancers, endpoints, storage, backup, logs, KMS, DNS, monitoring, and transfer. Tag cost owners, set budgets and alerts, monitor anomalies, use autoscaling and retention appropriately, and review reserved/savings commitments separately.

Before destruction or scale-down:

1. Preserve required data and audit evidence.
2. Remove public traffic/DNS and stop active consumers.
3. Back up databases and object data.
4. Review a destroy/replace plan.
5. Remove deletion protection only in an approved step.
6. Destroy application dependencies before networking.
7. Remove snapshots, log groups, Elastic IPs, orphaned volumes, hosted zones, and test state according to retention policy.

**References:** [AWS Well-Architected Framework](https://docs.aws.amazon.com/wellarchitected/latest/framework/welcome.html), [Terraform production practices](https://developer.hashicorp.com/terraform/cloud-docs/recommended-practices), [AWS Cloud Adoption Framework](https://aws.amazon.com/professional-services/CAF/), [AWS Cost Anomaly Detection](https://docs.aws.amazon.com/cost-management/latest/userguide/manage-ad.html).
