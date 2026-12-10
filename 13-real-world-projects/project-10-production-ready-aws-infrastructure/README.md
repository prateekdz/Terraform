# Project 10: Production-inspired AWS application foundation

## Important scope

This is a **production-inspired learning example**, not a production-ready
service. It includes a public ALB, private app instances, private RDS, encrypted
storage, multi-AZ database option, backups, and deletion protection. It omits
many workload-specific requirements (application deployment, TLS to targets,
centralized secrets rotation, WAF, detailed monitoring/alarms, multi-AZ NAT,
and organizational policy). Complete a workload threat model and review before
using any production account.

## Objective and architecture

```mermaid
flowchart TB
  Browser["Browser over HTTPS"] --> ALB["Public ALB with ACM cert"]
  ALB -->|HTTP inside VPC| ASG["Private app Auto Scaling group"]
  ASG -->|MySQL 3306| RDS["Isolated private encrypted RDS"]
  ASG --> NAT["Optional single NAT gateway"]
  NAT --> Internet["Outbound updates"]
```

The ALB redirects HTTP to HTTPS and requires an existing ACM certificate in the
same region. The demo app uses HTTP from the ALB to targets inside the VPC.
`main.tf` creates VPC/subnets/routes, security groups, ALB/listeners, launch
template/ASG, RDS and a log group. RDS password input uses Terraform ephemeral
values and the AWS provider's write-only password argument. The certificate
and database lifecycle inputs are declared in `main.tf` alongside their
references; `variables.tf` contains region, project, password, and NAT inputs.
The RDS subnet group uses dedicated private subnets whose route table has no
default route; application subnets use the optional NAT for outbound package
updates.

## Prerequisites

- Terraform `>= 1.10.0, < 2.0.0` and AWS provider `~> 6.0`.
- AWS permissions for EC2/VPC, ALB, RDS, IAM, ACM read, and CloudWatch.
- A valid ACM certificate ARN for the selected region and the DNS name clients
  will use. This example does not create DNS validation records or a Route 53
  record.
- Strong database password supplied via a protected secret source at runtime,
  e.g. `TF_VAR_db_password`; never save it to a committed file.
- Run from `13-real-world-projects/project-10-production-ready-aws-infrastructure`.

## Deploy and validate

Copy non-secret example inputs, then supply required values through a protected
environment or secret manager:

```powershell
Copy-Item terraform.tfvars.example terraform.tfvars
$env:TF_VAR_acm_certificate_arn = Read-Host "ACM certificate ARN"
$env:TF_VAR_db_password = Read-Host "Database password"
terraform fmt -check -recursive
terraform init
terraform validate
terraform plan
```

Inspect the account, region, ACM ARN, network routes, DB class, `multi_az`,
backup retention, and estimated costs. This may incur substantial charges.
After deliberate review:

```powershell
terraform apply
terraform output
```

Create/attach DNS separately to point the desired hostname at the ALB. No AWS
deployment or live plan was performed during authoring.

## Security and operations

- RDS is private, encrypted, has retention configured, deletion protection
  enabled, and requires a final snapshot on destroy. Use a unique
  `db_final_snapshot_identifier` for each teardown/recreation.
- Increment `db_password_version` when rotating the write-only password.
  Ephemeral inputs reduce Terraform plan/state persistence only for the
  supported argument; keep secrets out of logs and shell history.
- The ALB uses ACM TLS for client traffic; replace the demo HTTP target
  transport with TLS if workload requirements demand it.
- The ALB accepts public 80/443; app and DB ingress are scoped to upstream
  security groups. Review outbound egress and protect the private state backend.
- NAT is single-AZ and can be disabled, but app egress will then fail.
  Production resilience requires an intentional NAT-per-AZ or other egress
  architecture.
- Review RDS backups, retention, recovery tests, CloudWatch log retention,
  alarms, CloudTrail, WAF, rate limits, and cost controls before production.

## Cost and cleanup

ALB, NAT, Multi-AZ RDS, EC2/ASG, EBS, logs, public IPv4, and data transfer can
incur significant ongoing charges. Do not leave this stack running for practice.

RDS deletion protection defaults on, so cleanup is intentionally staged:

1. Back up required data and choose a unique final snapshot identifier.
2. In a reviewed change, set `db_deletion_protection = false` and apply.
3. Review the destroy plan; ensure it will create the final snapshot.
4. Run `terraform destroy` and verify the snapshot was retained as expected.
5. Remove the environment variables from the shell:

```powershell
Remove-Item Env:TF_VAR_db_password
Remove-Item Env:TF_VAR_acm_certificate_arn
```

Do not delete the final snapshot until its retention policy permits it.

## Troubleshooting

- **ALB certificate error:** certificate must exist in the ALB's region and be
  valid for the hostname.
- **DB creation error:** check supported engine/version/class combinations,
  password requirements, VPC subnet group, and quotas.
- **Apply cannot create the DB:** confirm the provider received
  `TF_VAR_db_password` without echoing or logging the value.
- **Destroy blocked:** disable RDS deletion protection through a reviewed
  change; do not skip snapshots to make teardown convenient.
- **No healthy targets:** inspect user-data/system logs, NAT path, target health,
  and security-group links.
- **Repeated teardown snapshot conflict:** supply a new unique final snapshot
  identifier before each destructive operation.
