# Terraform Automated Testing

Testing must prove syntax and behavior without granting a CI job authority it does not need. Prefer fast local/static checks, add selective provider plans, then use ephemeral integration infrastructure with short-lived credentials.

## Test layers

| Check | Typical scope | Safe default |
|---|---|---|
| `terraform fmt -check` | formatting | every change |
| `terraform validate` | type and schema | every change |
| `terraform providers schema` | provider compatibility | dependency updates |
| `terraform test` | module and configuration assertions | unit and integration test suites |
| `terraform plan` | exact provider-visible diff | PR and deployment branch |
| Integration test | real provider behavior | isolated ephemeral environment |
| Policy test | organization rules | all plans |

## Commands

```bash
terraform fmt -check -recursive
terraform init -backend=false -upgrade
terraform validate
terraform test
terraform plan -input=false -lock=true -detailed-exitcode -out=plan.tfplan
terraform providers lock -platform=linux_amd64
```

Use `-detailed-exitcode` only in a script that interprets exit code `2` as a valid plan with changes. Do not interpret plan success as an apply authorization.

## Native test example

```hcl
run "validates_private_bucket" {
  command = plan

  variables {
    bucket_name = "example-ci-test"
  }

  assert {
    condition     = aws_s3_bucket.example.force_destroy == false
    error_message = "The test bucket must not force destroy objects."
  }
}
```

Run Terraform tests against provider mock responses or an isolated account when possible. For real integration tests:

- Use a dedicated CI project/account and minimum quota.
- Use unique names and cleanup hooks.
- Set `TF_CLI_ARGS_plan=-lock=true` only if the backend supports locking.
- Create and destroy resources within one ephemeral CI job.
- Never use production state or production credentials.
- Remove test state and resources by CI success/failure cleanup, with cost alerts.

## Plan and policy controls

Add a policy engine after `terraform plan -out=plan.tfplan` and evaluate the JSON plan. Policy checks can block public networking, unapproved regions, destructive replacements, missing tags, or excessive costs. Store policy exceptions by ID and review.

Reference: [Terraform testing](https://developer.hashicorp.com/terraform/language/tests), [test documentation](https://developer.hashicorp.com/terraform/cli/commands/test), [validate](https://developer.hashicorp.com/terraform/cli/commands/validate), and [policy as code](https://developer.hashicorp.com/terraform/cloud-docs/policy-enforcement).
