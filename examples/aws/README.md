# AWS Terraform Example

## Cost and credential warning

**Before `apply`**, configure credentials using an AWS profile, environment credentials, or workload identity. Do not put keys in HCL or tfvars. This example creates an S3 bucket and may incur **storage, request, replication, logging, or KMS charges** depending on configuration and account activity. The example creates no EIPs, NAT gateways, compute, or databases.

Use an isolated learning account, set an explicit region, choose a unique bucket prefix, review the plan, and run `terraform destroy` when finished. Bucket deletion requires the bucket to be empty.

```shell
export AWS_REGION=us-east-1
terraform init
terraform fmt
terraform validate
terraform plan
terraform apply
terraform destroy
```

Baseline: Terraform CLI 1.17.3 checked 2026-12-10; AWS provider `~> 6.0`. The example was not claimed as tested here.

Official references: [AWS provider](https://registry.terraform.io/providers/hashicorp/aws/latest/docs), [AWS credentials](https://docs.aws.amazon.com/cli/latest/userguide/cli-chap-authentication.html), [S3](https://docs.aws.amazon.com/AmazonS3/latest/userguide/Welcome.html).
