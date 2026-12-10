# Intermediate Terraform Example

This example demonstrates typed maps, `for_each`, stable keys, locals, and a module-style data flow using the built-in `terraform_data` resource. It requires no providers or cloud credentials and should not create billable infrastructure.

```shell
terraform init
terraform fmt
terraform validate
terraform plan
terraform apply
terraform destroy
```

Baseline: Terraform CLI 1.17.3 checked 2026-12-10. The example was not claimed as tested here.

Official reference: [for_each](https://developer.hashicorp.com/terraform/language/meta-arguments/for_each).
