# `terraform fmt`

`terraform fmt` rewrites Terraform configuration files into canonical formatting. It is a formatting command, not a validator or infrastructure operation.

```shell
terraform fmt
terraform fmt -check -recursive
```

Without a path, Terraform formats `.tf` files in the current directory. `-recursive` includes subdirectories. `-check` reports whether files need formatting without modifying them and is appropriate for CI. `-diff` displays changes; `-write=false` prevents writes.

Run formatting before review so diffs emphasize semantic changes. Formatting is safe for source files but can modify files; inspect the diff before committing. A child module in a nested directory is still formatted when `-recursive` is used.

## What it does not do

`fmt` does not confirm that provider arguments exist, that references are valid, or that a plan is safe. Run `terraform validate` and `terraform plan` as separate steps. Formatting does not inspect state or provision resources.

Official reference: [fmt command](https://developer.hashicorp.com/terraform/cli/commands/fmt). See [HCL syntax](../03-terraform-language/hcl-syntax.md).
