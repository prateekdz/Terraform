# Drift detection

Drift is a difference between the recorded/configured infrastructure and the provider's current observations, often caused by manual changes or another automation system. Drift detection should prompt ownership and remediation decisions; it does not automatically mean Terraform should overwrite the change.

If an attribute is intentionally owned by an external controller, scope any ignore rule to that one attribute and explain the ownership:

```hcl
resource "aws_instance" "app" {
  ami           = var.ami_id
  instance_type = var.instance_type

  lifecycle {
    ignore_changes = [tags["last-reviewed-by"]]
  }
}
```

Do not ignore security-critical fields or use `ignore_changes = all` as a drift response.

## Inspecting drift with CLI

```shell
terraform plan -refresh-only
```

Review the refresh-only plan to see state updates reflecting remote changes. If accepted, apply the refresh-only plan to update state without changing remote infrastructure. Then compare ordinary configuration intent:

```shell
terraform plan
```

An ordinary plan may propose to revert out-of-band changes, update configuration to adopt them, or show replacement. Resolve ownership deliberately before applying. Use `ignore_changes` only for narrowly documented attributes intentionally managed elsewhere; it suppresses reconciliation and can hide security changes.

Schedule plans with read-only credentials where possible and use the exact backend, workspace, provider versions, and variables used for deployment. Plans and state may expose sensitive values; protect logs and saved plan artifacts. Ensure only one automation can apply to a state at a time.

## Hosted platform distinction

HCP Terraform/Enterprise offers workspace runs, policy, and platform-specific drift/health workflows depending on edition and configuration. These are not the same as a Terraform CLI refresh-only plan. Establish which system is authoritative, and avoid competing scheduled plans or applies.

**Pitfalls:** a refresh-only plan updates Terraform's view but does not remediate remote drift. A stale credential can make resources appear missing. Do not apply a plan that destroys or replaces resources until the difference is understood.

**References:** [Refresh-only planning](https://developer.hashicorp.com/terraform/cli/commands/plan#refresh-only-mode), [Drift and state](https://developer.hashicorp.com/terraform/tutorials/state/resource-drift), [HCP Terraform](https://developer.hashicorp.com/terraform/cloud-docs).
