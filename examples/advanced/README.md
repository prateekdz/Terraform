# Advanced Terraform Example

This provider-free example demonstrates `moved`-ready stable addresses, lifecycle behavior, preconditions, and `terraform_data` dependency chaining. It creates no billable infrastructure.

```shell
terraform init
terraform fmt
terraform validate
terraform plan
terraform apply
terraform destroy
```

Baseline: Terraform CLI 1.17.3 checked 2026-12-10. The example was not claimed as tested here.

Official references: [Lifecycle](https://developer.hashicorp.com/terraform/language/meta-arguments/lifecycle), [Preconditions](https://developer.hashicorp.com/terraform/language/checks).
