# Policy as code

Policy as code turns organization rules into reviewable, automated checks. Terraform policy should cover configuration, provider/module trust, plan changes, secrets, identity, network, encryption, and cost before apply.

## Types of checks

- Formatting and static checks: `terraform fmt -check`.
- Schema and reference checks: `terraform validate`.
- Security/misconfiguration tests: tfsec, Checkov, Trivy, or a HashiCorp-approved policy framework.
- Plan policy: OPA/Rego, Sentinel, or a CI tool that evaluates JSON plans.
- IAM analysis: AWS IAM Access Analyzer and policy evaluation.
- Supply-chain checks: lock file, signed modules, SBOM/provenance, and registry allowlists.
- Runtime guardrails: AWS Organizations SCP, permission boundaries, Config, Security Hub, and tagging policies.

Policy execution must not expose Terraform plan or state secrets in public CI logs.

## Testable modules

Write module inputs and validations that prevent unsupported or unsafe combinations:

```hcl
variable "publicly_accessible" {
  type    = bool
  default = false

  validation {
    condition     = var.publicly_accessible == false
    error_message = "Public database endpoints are not allowed."
  }
}
```

An application may require a public ingress, but policy should define a reviewed exception rather than silently changing every database default.

## Plan analysis

CI can generate a plan and evaluate it in a separate protected job:

```shell
terraform init -lockfile=readonly
terraform validate
terraform plan -out=tfplan
terraform show -json tfplan > tfplan.json
```

Protect `tfplan.json` and delete it after policy evaluation. Policy tools can be bypassed if they parse an untrusted or stale plan; apply the exact plan approved by CI.

## Ownership

Policy rules need an owner and exception process. A broad ignore rule is a bypass, not remediation. Record false positives, target resource types/addresses, severity, and expiration. Keep a rollback path and test policy changes against expected pass/fail cases.

**Cost and cleanup:** Policy tooling, CI runners, Cloud/NIST check products, Config rules, Security Hub, and log ingestion can be billable. Remove test evaluator workspaces, artifacts, log streams, and CI secrets after validation.

**References:** [Terraform test](https://developer.hashicorp.com/terraform/language/tests), [Terraform validate](https://developer.hashicorp.com/terraform/cli/commands/validate), [OPA](https://www.openpolicyagent.org/docs/latest/), [AWS Organizations policy types](https://docs.aws.amazon.com/organizations/latest/userguide/orgs_manage_policies.html).
