# Project 02: Private S3 static site with CloudFront

## Objective

Serve a sample static page through CloudFront while keeping the S3 origin private.
Terraform uploads `site/index.html`, creates an Origin Access Control (OAC), and
grants that distribution read-only access to the bucket.

## Prerequisites

- Terraform `>= 1.10.0, < 2.0.0` and AWS provider `~> 6.0`.
- AWS CLI credentials with narrowly scoped S3 and CloudFront permissions.
- Run all Terraform commands from this project directory.

## Architecture

```mermaid
flowchart LR
  Browser["Browser over HTTPS"] --> CF["CloudFront distribution"]
  CF -->|OAC SigV4 request| S3["Private S3 origin"]
  TF["Terraform"] -->|uploads site/index.html| S3
```

## Files and resources

- `versions.tf`, `provider.tf`: version constraints and region.
- `variables.tf`, `terraform.tfvars.example`: project and region inputs.
- `main.tf`: encrypted, versioned private bucket, uploaded `aws_s3_object`,
  CloudFront OAC/distribution and a SourceArn-scoped bucket policy.
- `outputs.tf`: distribution URL and identifiers.
- `site/index.html` and `site/404.html`: sample pages uploaded to the origin.
- `upload.ps1`: optional helper for uploading additional local site content;
  review it before use and do not upload secret files.

The bucket blocks public access and has no static website endpoint. CloudFront
uses the bucket's regional REST endpoint and redirects HTTP viewers to HTTPS.

## Deploy and validate

From `13-real-world-projects/project-02-s3-static-website`:

```powershell
Copy-Item terraform.tfvars.example terraform.tfvars
terraform fmt -check -recursive
terraform init
terraform validate
terraform plan
```

Review the plan for the account, region, distribution, policy, and cost before
applying:

```powershell
terraform apply
terraform output -raw cloudfront_url
```

CloudFront deployment takes time. Once the distribution is deployed, open the
URL. Expected content includes “Deployed with Terraform”. Optional checks:

```powershell
aws cloudfront get-distribution --id (terraform output -raw cloudfront_distribution_id)
aws s3api get-public-access-block --bucket (terraform output -raw bucket_name)
```

No AWS deployment or test was performed while authoring this project.

## Security and cost

- Keep all S3 public-access-block settings enabled; do not enable website
  hosting or public ACLs.
- The bucket policy grants `s3:GetObject` to CloudFront only and constrains
  `AWS:SourceArn` to this distribution.
- Do not upload `.env`, secrets, Terraform state, or credentials as website
  content.
- S3 requests/storage, CloudFront requests/data transfer, and invalidations
  may incur charges. Review current AWS pricing and destroy disposable stacks.
- `force_destroy = false`; versioning retains noncurrent objects, which must be
  removed before bucket deletion.

## Cleanup

Inspect `terraform plan -destroy` and confirm no useful data remains. Because
the bucket is versioned and `force_destroy` is false, remove current and
noncurrent object versions with an approved S3 cleanup process first. Then run:

```powershell
terraform destroy
```

Wait for CloudFront deletion to complete and check the account for leftover
versions or resources before considering cleanup complete.

## Troubleshooting

- **CloudFront 403:** verify deployment status, OAC association, object key, and
  the bucket policy's distribution SourceArn.
- **Default page missing:** check that `site/index.html` exists and the object
  is uploaded as `index.html`.
- **Bucket destroy fails:** versioning leaves object versions; empty every
  version before retrying.
- **CloudFront apply fails:** verify account permissions, quotas, and that
  Terraform is using the intended region/account.
