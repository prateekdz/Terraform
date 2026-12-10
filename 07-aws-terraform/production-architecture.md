# Production architecture

A production AWS architecture should separate trust boundaries, make state and credentials protected, remove public data paths, define recovery objectives, and automate review/cleanup. Terraform expresses infrastructure, but accounts, AWS Organizations, IAM, CI/CD policy, and operating procedures determine whether the configuration is safe.

## Baseline pattern

```text
Internet
  |
 Route 53
  |
 public ALB in two AZs
  |
 private application ASG/EKS workloads
  |
 private RDS Multi-AZ + approved AWS endpoints
```

Supporting controls include CloudTrail, AWS Config, encrypted S3 remote state, DynamoDB or native S3 locking, CloudWatch or OpenSearch logs, Secrets Manager, AWS KMS, backup vaults, alarms, and an incident owner.

A representative Terraform layout separates accounts/stacks by blast radius:

```text
env/prod/
├── network/
├── platform/
├── application/
├── data/
└── observability/
```

Use remote state per stack and explicit state consumers. A network state should not be accidentally consumed by an unrelated application. Backend credentials must use protected CI workload identity or deployment role assumptions, not developer long-lived keys.

## Network and identity

- Private application and data subnets.
- Public subnets only for load balancers/NAT/VPN/other internet-facing infrastructure.
- NAT gateways per AZ or endpoints for approved AWS destinations.
- Security groups for source identity, not just CIDR convenience.
- Separate workload roles for applications, nodes, CI, and Terraform operations.
- Scoped role assumptions and `iam:PassRole` conditions.
- Organization SCPs and permission boundaries where appropriate.
- No credentials or secrets in source, state output, plan files, or dashboards.

## Data and availability

Use RDS Multi-AZ or an appropriate managed database topology, cross-zone application replacement, health checks, backups, encryption, and documented restore tests. S3 versioning/lifecycle and backup vault policies protect data but do not replace recovery procedures.

Define:

- RPO and RPO testing evidence.
- RTO and restore runbooks.
- Maintenance and backup windows.
- Failure domain priorities.
- Data retention and deletion.
- Dependency maps and throttling behavior.
- Change/rollback and disaster-recovery owners.

## Terraform workflow

```shell
terraform fmt -check -recursive
terraform init -lockfile=readonly
terraform validate
terraform plan -out=tfplan
terraform apply tfplan
```

CI should run provider/module/security checks, generate a plan, require approval, apply the exact reviewed plan, and isolate concurrent deployments. Store plan and state securely; both can contain sensitive values. Lock providers and modules and review supply-chain updates.

## Cost and cleanup

A production-like example can incur continuous charges from NAT gateways, load balancers, RDS, EC2/EKS, EBS, logs, backups, KMS, DNS, VPN, and data transfer. Tag resources, set budgets and anomaly alerts, configure retention, and assign an owner.

Before destructive testing:

1. Back up required data and verify it can be restored.
2. Turn off production traffic and remove public DNS.
3. Review a destroy plan and dependency graph.
4. Remove deletion protection only in a reviewed change.
5. Destroy application, load balancer, nodes, database, NAT, endpoints, and networking in dependency order.
6. Remove snapshots, logs, buckets, retained objects, Elastic IPs, hosted zones, and state after the retention window.

**References:** [AWS Well-Architected](https://docs.aws.amazon.com/wellarchitected/latest/framework/welcome.html), [VPC architecture](https://docs.aws.amazon.com/vpc/latest/userguide/what-is-amazon-vpc.html), [Terraform S3 backend](https://developer.hashicorp.com/terraform/language/backend/s3), [AWS Organizations](https://docs.aws.amazon.com/organizations/latest/userguide/orgs_introduction.html).
