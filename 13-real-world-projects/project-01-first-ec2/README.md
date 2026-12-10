# project-01-first-ec2

## Objective

Deploy a small Amazon Linux EC2 instance in a dedicated public subnet with no inbound security-group rules. Use Systems Manager Session Manager instead of SSH. The public IP provides outbound access to SSM endpoints; restrict outbound access further for a locked-down environment.

## Prerequisites

- Terraform `>= 1.10.0, < 2.0.0`
- AWS CLI configured with credentials and permission to create the listed resources
- An AWS account with permissions to create a VPC, subnet, route, IAM role/profile, security group, and EC2 instance.
- A region with at least one available Availability Zone and the Amazon Linux 2023 SSM AMI parameter.
- Run all commands from `13-real-world-projects/project-01-first-ec2`.

## Architecture

```mermaid
flowchart LR
  Operator["Operator"] --> SSM["Systems Manager Session Manager"]
  SSM --> EC2["EC2 instance (no inbound rules)"]
  EC2 --> IGW["Internet Gateway for outbound SSM"]
```

## Directory layout

```text
├── main.tf                 # VPC, public subnet, route, IAM, SG and EC2
├── variables.tf            # Region, instance size, AMI SSM parameter
├── outputs.tf              # Instance, VPC, subnet, private/public IPs
├── versions.tf / provider.tf
└── terraform.tfvars.example
```

## Resource explanation

The source creates the VPC/IGW/public route, subnet, no-ingress security group,
EC2 instance, encrypted gp3 root volume, IMDSv2 requirement, and an EC2 IAM
instance profile with `AmazonSSMManagedInstanceCore`. The role grants SSM
management, not application permissions. The instance is assigned a public IP
for outbound SSM connectivity; it is not exposed to unsolicited inbound traffic
because its security group has no ingress rules.

## Deployment

From the project directory, optionally create a local variables file:

```powershell
Copy-Item terraform.tfvars.example terraform.tfvars
```

Set credentials using your normal AWS profile/role mechanism and confirm the
target account. Then initialize and review the plan:

```powershell
terraform fmt -recursive
terraform init
terraform validate
terraform plan
```

Apply only after inspecting the plan:

```powershell
terraform apply
```

Connect using the instance ID from `terraform output -raw instance_id`:

```powershell
aws ssm start-session --target <instance-id> --region us-east-1
```

## Expected outputs

Run:

```powershell
terraform output
```

Outputs are documented in `outputs.tf` and expose only identifiers or endpoints needed for follow-up validation.

## Validation/testing

```powershell
terraform fmt -check -recursive
terraform validate
terraform plan
terraform state list
```

Confirm the instance is `Online` in Systems Manager and inspect networking:

```powershell
aws ssm describe-instance-information --region us-east-1
aws ec2 describe-instances --instance-ids (terraform output -raw instance_id) --region us-east-1
```

Review the Terraform plan and `terraform state list`; no command here was run against AWS.

## Security

- No inbound ingress, including SSH, is allowed.
- IMDSv2 is required and the root EBS volume is encrypted.
- The instance gets a public IP only for outbound connectivity; tighten egress and use VPC endpoints in hardened environments.
- The EC2 role has the AWS managed SSM core policy. Do not attach application permissions to this role unless needed and scoped.
- `.gitignore` excludes local `terraform.tfvars`; never place credentials in it.

## Cost

**Cost warning:** EC2 runtime, the public IPv4 address, and EBS storage can incur charges. Destroy the project promptly after practice and inspect the AWS bill.

## Safe cleanup

Destroy in the same AWS region/profile and state used for apply:

```powershell
terraform plan -destroy
terraform destroy
```

Inspect the destroy plan first; then confirm the interactive destroy. Confirm that the instance, EBS volume, and networking resources are gone.

## Troubleshooting

- **Credentials/region errors:** run `aws sts get-caller-identity` and verify the configured region.
- **Provider initialization:** confirm internet access and the pinned provider constraints.
- **Resource name conflicts:** change the project/name prefix or choose a unique S3 bucket name.
- **Permission denied:** inspect CloudTrail and the IAM identity used by Terraform.
- **State mismatch:** do not delete state manually; compare `terraform plan`, locking, and backend configuration.
- **No private connectivity:** for NAT, VPN, or private EKS endpoints, verify route tables and network reachability.
- **Instance not registered in SSM:** verify the IAM instance profile, SSM agent status, outbound HTTPS connectivity, and supported region.
- **No route:** ensure the subnet association uses the public route table and the IGW is attached.

This project is not claimed to have been deployed or tested in AWS. Validate all plans and costs in your account.
