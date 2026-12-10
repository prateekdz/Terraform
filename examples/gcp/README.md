# Google Cloud Terraform Example

## Cost and credential warning

**Before `apply`**, authenticate with Application Default Credentials or a workload identity mechanism and select an isolated project. Do not put service-account key JSON in HCL or tfvars. Cloud Storage may incur storage, network, operations, and retention charges. Review project billing and public-access settings.

```shell
gcloud auth application-default login
export GOOGLE_PROJECT="<existing-billing-enabled-project>"
terraform init
terraform fmt
terraform validate
terraform plan
terraform apply
terraform destroy
```

Terraform's provider project variable is more explicit than relying on an environment variable. Bucket names are globally unique.

Baseline: Terraform CLI 1.17.3 checked 2026-12-10; Google provider `~> 7.0`. The example was not claimed as tested here.

Official references: [Google provider](https://registry.terraform.io/providers/hashicorp/google/latest/docs), [Application Default Credentials](https://cloud.google.com/docs/authentication/application-default-credentials), [Cloud Storage](https://cloud.google.com/storage/docs).
