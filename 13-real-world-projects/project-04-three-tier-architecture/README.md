# Project 04: Three-tier AWS application foundation

## Objective

Build a learning-sized network with a public ALB, private Auto Scaling web
instances, and an isolated private MySQL database. The sample app serves a
health page; it demonstrates network segmentation rather than application
business logic.

## Architecture

```mermaid
flowchart TB
  Internet["Internet"] --> ALB["Public ALB :80"]
  ALB --> AppSG["App SG :8080 from ALB only"]
  AppSG --> App["ASG in app-private subnets"]
  App -->|MySQL 3306| DB["RDS in isolated DB subnets"]
  App --> NAT["Single NAT for app outbound"]
  NAT --> Internet
```

`main.tf` creates two public subnets for the ALB, two app-private subnets with
a shared NAT route, and two DB-private subnets with no default route. The ALB
security group accepts HTTP; the app security group accepts port 8080 only from
the ALB; the DB security group accepts MySQL only from the app group.
`aws_launch_template` installs a simple Python HTTP health page.
`aws_db_instance` uses encrypted storage and an ephemeral write-only password.
`variables.tf` and `outputs.tf` define inputs and ALB/DB endpoints.

## Prerequisites

- Terraform `>= 1.10.0, < 2.0.0`; AWS provider `~> 6.0`.
- AWS permissions to create VPC, IAM, NAT, ALB, ASG, and RDS resources.
- Set a strong database secret through `TF_VAR_db_password` using a local
  protected environment or secret manager; do not put it in a committed
  `.tfvars` file.
- Run commands from `13-real-world-projects/project-04-three-tier-architecture`.

## Deploy and validate

```powershell
Copy-Item terraform.tfvars.example terraform.tfvars
$env:TF_VAR_db_password = Read-Host "Database password"
terraform fmt -check -recursive
terraform init
terraform validate
terraform plan
```

Inspect the plan carefully: this creates a NAT gateway, ALB, ASG instances,
and RDS. Apply only with budget approval:

```powershell
terraform apply
terraform output
```

The sample ALB listener uses HTTP for simplicity. Do not expose it as a
production service; see Project 10 for the certificate-backed HTTPS example.

## Security and cost

The RDS instance is private and its DB subnets have no internet route. The
password uses Terraform ephemeral input and the provider's write-only argument;
set the version variable higher when rotating. This teaching database has
deletion protection disabled and skips a final snapshot, so it is disposable.
Change those settings and design a backup/snapshot-retention process before
production use.

NAT gateway, ALB, EC2, RDS, EBS, and data-transfer usage incur charges. The
single NAT is shared across AZs to limit cost but is not highly available and
may cause cross-AZ traffic charges. Avoid leaving this stack running.

## Cleanup

Because this is a disposable database, inspect the destroy plan and deliberately
confirm destruction. If you changed the RDS snapshot/deletion settings, remove
deletion protection and manage snapshots according to your retention policy.

```powershell
terraform plan -destroy
terraform destroy
Remove-Item Env:TF_VAR_db_password
```

## Troubleshooting

- **ALB targets unhealthy:** inspect target-group health, app SG source, ASG
  capacity, and EC2 user-data logs via Systems Manager.
- **App cannot install/start:** check private route through NAT, instance
  initialization logs, and Python package availability.
- **RDS creation failure:** verify DB instance class availability, subnet group
  spans AZs, password policy, and account quotas.
- **Database connection blocked:** confirm app and DB SG relationship and
  port 3306; do not make RDS public to debug.
