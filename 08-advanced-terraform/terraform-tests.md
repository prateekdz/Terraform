# Terraform tests and mocks

Terraform tests use `.tftest.hcl` or `.tftest.json` files to exercise a configuration with `terraform test`. Tests can run plans or applies; apply tests may create real infrastructure and incur cost. Use an isolated test account, unique names, limited permissions, and predictable cleanup for tests that contact providers.

## Plan test with a mock provider

```hcl
mock_provider "aws" {
  mock_resource "aws_s3_bucket" {
    defaults = {
      arn = "arn:aws:s3:::example-test-bucket"
    }
  }
}

run "bucket_name_is_configured" {
  command = plan

  variables {
    bucket_name = "example-test-bucket"
  }

  assert {
    condition     = aws_s3_bucket.this.bucket == "example-test-bucket"
    error_message = "The bucket should use the configured name."
  }
}
```

Mock providers and mock resource/data-source behavior allow focused tests without making provider API calls. Specify defaults only where the test relies on them; mock data is not evidence that the remote service accepts the configuration. Tests may also override selected resources or data sources where supported by the test language.

Test meaningful contracts: validation failures, key outputs, security-relevant defaults, and expected plans. Keep examples separate from module root configuration and run `terraform fmt -check`, `terraform validate`, and targeted `terraform test`. Provider schema changes may require updating mocks.

## CLI and hosted platform

Terraform CLI runs tests locally or in CI. HCP Terraform/Enterprise workspaces provide remote run and policy workflows; whether and how tests run remotely depends on the platform and configured workflow. Do not assume CLI test execution automatically deploys tests to hosted workspaces.

**Pitfalls:** an `apply` test is not a dry run. Mocking cannot verify IAM permissions, eventual consistency, service quotas, or real provider API behavior. Keep test credentials isolated and never include production secrets in test variables or logs.

**References:** [Terraform tests](https://developer.hashicorp.com/terraform/language/tests), [Mock providers](https://developer.hashicorp.com/terraform/language/tests/mocking), [Test command](https://developer.hashicorp.com/terraform/cli/commands/test).
