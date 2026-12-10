# Project 09: Private-network EKS infrastructure

## Objective and architecture

Create an EKS cluster with a private API endpoint, private managed node group,
public subnets for load-balancer placement, and one NAT gateway for node
outbound access. This is a learning foundation, not a production-hardened
cluster baseline.

```mermaid
flowchart TB
  Operator["Operator on VPC/VPN"] -->|private API| EKS["EKS control plane"]
  EKS --> Nodes["Managed nodes in private subnets"]
  Nodes --> NAT["Single NAT Gateway"]
  NAT --> Internet["AWS APIs / image pulls"]
  EKS --> Pub["Public subnets for internet-facing load balancers"]
```

`main.tf` creates VPC/subnets/routes, NAT, cluster/node IAM roles and
attachments, cluster, and managed node group. `provider.tf` configures the AWS
and Kubernetes providers. The public Kubernetes API is disabled by default;
set `endpoint_public_access = true` only with trusted `api_allowed_cidrs`.
Choose a Kubernetes version currently supported by EKS in the selected region.

## Prerequisites

- Terraform `>= 1.10.0, < 2.0.0`, AWS provider `~> 6.0`, and compatible
  Kubernetes provider `~> 2.38`.
- AWS credentials with scoped EKS, EC2/VPC, IAM, and role-attachment
  permissions.
- For the default private endpoint, a runner/operator with network access to
  the VPC (VPN, Direct Connect, or a private runner).
- Run commands from `13-real-world-projects/project-09-eks-infrastructure`.

## Deploy and verify

```powershell
Copy-Item terraform.tfvars.example terraform.tfvars
terraform fmt -check -recursive
terraform init
terraform validate
terraform plan
```

Review the cluster version, API exposure, IAM attachments, node capacity,
subnets, and NAT cost. Apply only after review:

```powershell
terraform apply
aws eks update-kubeconfig --region us-east-1 --name (terraform output -raw cluster_name)
kubectl get nodes
```

The configured Kubernetes provider requires network connectivity to the private
API. If provider initialization cannot reach a newly created cluster, separate
cluster creation and Kubernetes workload configuration into two roots/stages.
No cluster was deployed during authoring.

## Security and cost

The API is private-only by default, nodes are in private subnets, and the node
group uses an IAM role. If enabling the public endpoint, set narrow trusted
CIDRs; the input validation disallows an unrestricted empty allowlist. Review
cluster authentication/RBAC, upgrade cadence, logging, secrets encryption,
node access, image provenance, and add-on permissions before production.

EKS control plane, EC2 nodes, EBS, NAT, and data transfer can incur substantial
ongoing charges. The single NAT gateway is not AZ-resilient. Review AWS pricing
and avoid leaving a cluster running.

## Cleanup

Run `terraform plan -destroy`, confirm the cluster and node-group removal, then
`terraform destroy`. Do not delete the VPC or IAM roles manually while the
cluster remains. Verify EIPs/NAT gateways and EBS volumes are gone.

## Troubleshooting

- **Cluster API timeout:** confirm private network reachability and endpoint
  setting; do not enable public access as an unreviewed shortcut.
- **Node group fails to join:** check node role policies, subnet routes, DNS,
  NAT, and EKS cluster status.
- **Unsupported Kubernetes version:** use AWS's current supported version list
  for the selected region and update `kubernetes_version`.
- **Quota/instance errors:** check EKS, EC2, EIP, and VPC quotas and node
  instance-type availability.
- **Provider cannot initialize:** avoid a same-stage Kubernetes provider
  dependency on an inaccessible new cluster; split stages as noted above.
