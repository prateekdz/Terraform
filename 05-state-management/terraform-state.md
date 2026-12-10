# Terraform state

Terraform state is Terraform CLI's record of how configuration objects correspond to real infrastructure. It stores resource identities, dependency information, and values needed to plan changes; it is not merely a cache and may contain secrets even when those secrets are marked `sensitive`.

## What state does

During refresh and planning, Terraform compares configuration with provider observations and the prior state to propose changes. By default, Terraform CLI stores state locally in `terraform.tfstate`. A configured backend instead stores it remotely and may provide collaboration features. State is tied to a root configuration and its provider/resource addresses; do not casually share one state across unrelated stacks.

```hcl
terraform {
  required_version = ">= 1.17.3"

  backend "s3" {
    bucket       = "acme-tf-state"
    key          = "prod/network/terraform.tfstate"
    region       = "us-east-1"
    encrypt      = true
    use_lockfile = true
  }
}
```

Backend blocks are initialized with `terraform init`; backend settings cannot use normal input variables or resource references. Supply environment-specific backend values with a partial backend configuration file or command-line options, and keep credentials out of configuration and source control.

Useful read-only inspection commands include `terraform state list`, `terraform state show ADDRESS`, and `terraform show`. State commands operate on the selected workspace/backend; check the current directory and workspace before changing anything.

## Operating safely

Use a remote backend with access controls and locking for shared work. Review plans before applying, coordinate ownership of a state, and keep configuration, provider versions, and state lifecycle aligned. `terraform state` subcommands and `terraform apply` can change state or infrastructure; state surgery is a recovery operation, not a routine workflow.

Never publish state or plan files. Marking a value `sensitive` hides it in common CLI output but does not encrypt it in state. Protect local and remote state, restrict readers as well as writers, and avoid putting credentials into outputs or state unless required.

**Pitfalls:** deleting state does not delete infrastructure; it makes Terraform forget it. Conversely, removing configuration without a lifecycle plan can destroy managed objects. A state backup can itself expose secrets and must be access-controlled, encrypted, retained only as long as needed, and verified before recovery.

**References:** [State](https://developer.hashicorp.com/terraform/language/state), [Backends](https://developer.hashicorp.com/terraform/language/backend), [State commands](https://developer.hashicorp.com/terraform/cli/commands/state).
