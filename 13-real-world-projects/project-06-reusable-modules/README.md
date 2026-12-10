# Project 06: Reusable VPC and EC2 modules

## Objective and architecture

Compose a reusable network module and a reusable EC2 module using local module
sources. The instance is in a public subnet for outbound Systems Manager
connectivity, but has no inbound security-group rules; SSM is preferred over SSH.

```mermaid
flowchart LR
  Root["Root configuration"] --> VPC["modules/vpc"]
  Root --> Compute["modules/ec2"]
  VPC --> Net["VPC + public/private subnet"]
  Compute --> EC2["EC2 + encrypted disk + SSM role"]
  EC2 -->|no ingress; outbound SSM| AWS["AWS Systems Manager"]
```

`modules/vpc` owns the VPC, IGW, public/private subnets, and public routing.
`modules/ec2` accepts a VPC ID, subnet ID, instance type, and project name,
then creates an encrypted IMDSv2 EC2 instance and its scoped-purpose SSM role.
The root `main.tf` composes the modules; variables/outputs form the module
interface.

## Prerequisites

- Terraform `>= 1.10.0, < 2.0.0`; AWS provider `~> 6.0`.
- AWS permissions for EC2, VPC, IAM role/profile, and SSM.
- Run all commands from `13-real-world-projects/project-06-reusable-modules`.

## Deploy and validate

```powershell
Copy-Item terraform.tfvars.example terraform.tfvars
terraform fmt -check -recursive
terraform init
terraform validate
terraform plan
```

Review the IAM role, routes, public IP, and instance type. Apply only after
approving the plan:

```powershell
terraform apply
terraform output
aws ssm start-session --target (terraform output -raw instance_id) --region us-east-1
```

No AWS deployment was performed during authoring.

## Security and cost

The instance has no inbound security-group rules, an encrypted gp3 root volume,
IMDSv2 required, and `AmazonSSMManagedInstanceCore` attached to its instance
role. Outbound access is open for this compact lab; narrow it or use VPC
endpoints in a controlled environment. Do not add SSH ingress as a shortcut.
EC2, EBS, public IPv4, and data-transfer usage can incur charges.

## Cleanup

Review the plan, then destroy:

```powershell
terraform plan -destroy
terraform destroy
```

Confirm EC2, EBS, EIP/public IPv4, and VPC resources are removed.

## Troubleshooting

- **Module source not found:** run `terraform init` from the root module folder
  and verify relative paths.
- **SSM not online:** check role attachment, SSM agent, network egress, and
  region.
- **Subnet unavailable:** select a region with at least one available AZ.
- **IAM access denied:** use a narrowly scoped provisioning identity that can
  create the specific role and attach the SSM managed policy.
