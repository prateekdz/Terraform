# Project 03: Custom AWS VPC

## Objective and architecture

Build a configurable VPC with public and private subnets in multiple AZs,
internet routing for public subnets, and optional single-NAT outbound routing
for private subnets.

```mermaid
flowchart TB
  IGW["Internet Gateway"] --> PubRT["Public route table"]
  PubRT --> Pub1["Public subnet AZ-1"]
  PubRT --> Pub2["Public subnet AZ-2"]
  PrivRT["Private route table"] --> NAT["Optional NAT Gateway"]
  NAT --> IGW
  PrivRT --> Priv1["Private subnet AZ-1"]
  PrivRT --> Priv2["Private subnet AZ-2"]
```

`main.tf` creates the VPC, IGW, subnets, route tables and associations, and
optionally an EIP/NAT gateway. `variables.tf` controls CIDR, AZ count, project
name, and NAT creation. `outputs.tf` exposes the VPC and subnet IDs. Provider and
version constraints are in `provider.tf` and `versions.tf`.

## Prerequisites

- Terraform `>= 1.10.0, < 2.0.0`; AWS provider `~> 6.0`.
- AWS account and credentials with permissions for VPC, subnet, routes, EIP,
  and NAT resources.
- Run commands from `13-real-world-projects/project-03-custom-vpc`.

## Deploy and verify

```powershell
Copy-Item terraform.tfvars.example terraform.tfvars
terraform fmt -check -recursive
terraform init
terraform validate
terraform plan
```

Inspect the number of AZs, subnet CIDRs, and NAT setting in the plan. NAT
gateways can be expensive; disable them for a VPC-only exercise that does not
need outbound internet. Apply only after review:

```powershell
terraform apply
terraform output
terraform state list
```

No AWS deployment was performed while authoring this project.

## Security and cost

This project creates no security groups, instances, or public services. Public
subnets have routes to the IGW; private subnets have no public IP mapping.
Enabling NAT permits outbound internet from private subnets, not unsolicited
inbound connections. A single NAT gateway is a cost-saving teaching tradeoff,
not AZ-resilient production egress. NAT gateway hourly and data-processing
charges plus an EIP can accrue continuously. Review AWS pricing first.

## Cleanup

Inspect `terraform plan -destroy`, verify that no dependent resources remain,
then run `terraform destroy`. Check the VPC console for leftover EIPs/NAT
gateways if destruction is interrupted.

## Troubleshooting

- **Not enough AZs:** reduce `az_count` or select a region with sufficient
  available zones.
- **Invalid subnet CIDR:** ensure the VPC is large enough for each generated
  `/24` subnet; avoid overlapping indexes.
- **Private subnet has no egress:** verify NAT creation and the private route
  table association.
- **NAT/EIP deletion blocked:** remove dependent routes/resources first and
  check whether the EIP is still allocated.
