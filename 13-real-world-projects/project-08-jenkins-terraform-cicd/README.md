# Project 08: Jenkins host and Terraform pipeline

## Objective and architecture

Provision an EC2-based Jenkins learning host in private subnets. It has no
inbound rules and uses Systems Manager for administration. `Jenkinsfile`
demonstrates formatting, validation, a main-branch plan, approval, and apply;
it is a pipeline skeleton, not a fully bootstrapped production CI service.

```mermaid
flowchart LR
  Operator["Operator"] --> SSM["Systems Manager"]
  SSM --> Jenkins["Private Jenkins EC2"]
  Jenkins --> NAT["NAT gateway for package downloads"]
  Jenkins --> Repo["Git repository"]
  Jenkins -. "short-lived role required" .-> Backend["Protected Terraform backend"]
```

`main.tf` creates a VPC, NAT, private subnets, EC2 SSM role/profile and Jenkins
host. `Jenkinsfile` serializes jobs, gates plan/apply to `main`, and requires an
approval. The example uses local state unless you configure a real shared
backend. Jenkins credentials and a tightly scoped deployment identity are
intentionally not provisioned by this starter.

## Prerequisites

- Terraform `>= 1.10.0, < 2.0.0`; AWS provider `~> 6.0`.
- AWS account permissions for VPC, NAT, EC2, and IAM resources.
- Run commands from `13-real-world-projects/project-08-jenkins-terraform-cicd`.

## Deploy and validate

```powershell
Copy-Item terraform.tfvars.example terraform.tfvars
terraform fmt -check -recursive
terraform init
terraform validate
terraform plan
```

Review the resources and costs before applying. NAT, EC2, EBS, and public
addresses may incur charges:

```powershell
terraform apply
terraform output
aws ssm start-session --target (terraform output -raw jenkins_instance_id) --region us-east-1
```

Jenkins installation occurs through user data and can take several minutes.
Check EC2 system logs/SSM if the service is not ready. The example Jenkinsfile
must be run by an appropriately configured Jenkins multibranch pipeline.

## Production hardening

- Add a remote backend with lock support before team use; keep bootstrap and
  application states separate.
- Configure Jenkins to use short-lived workload credentials (e.g. a purpose-
  built credential broker/OIDC integration) scoped to the target state/resources.
  Do not attach broad infrastructure permissions to the Jenkins host role.
- Store pipeline artifacts securely and expire saved plans. Require independent
  review and environment approval for production.
- Restrict admin access to SSM, harden Jenkins/plugin management, back up
  Jenkins configuration, and monitor the host.
- This example does not provision a shared backend, OIDC integration, or a
  fully managed Jenkins controller; do not treat it as production-ready CI.

## Cost and cleanup

NAT gateway hourly/data charges and EC2/EBS costs continue while running. Inspect
the destroy plan, ensure no Jenkins data needs preserving, and then:

```powershell
terraform plan -destroy
terraform destroy
```

Confirm the NAT gateway/EIP and volumes are deleted. Preserve or export Jenkins
configuration before cleanup if needed.

## Troubleshooting

- **Jenkins not reachable:** there is deliberately no inbound port. Use SSM and
  configure secure access through a VPN/bastion or a protected ALB only if
  required.
- **Jenkins service fails:** inspect user-data/system logs; package installation
  requires working private-subnet egress via NAT.
- **Terraform job cannot authenticate:** configure a short-lived scoped
  credential mechanism and remote backend; EC2's SSM role is not the apply role.
- **Concurrent state writes:** use backend locking and serialized pipeline
  execution; do not disable locks.
