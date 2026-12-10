# Moved and removed blocks

Use a `moved` block to refactor Terraform addresses while preserving the existing state binding. Keep migration declarations in configuration long enough for all consumers and workspaces to pass through the refactor.

```hcl
moved {
  from = aws_instance.web
  to   = module.compute.aws_instance.web
}
```

Moved blocks can represent changes such as renaming a resource, moving it into a module, or changing supported instance keys. Terraform displays the address transition in the plan. Validate every relevant workspace and retain the block across release branches used by operators. Removing it too early can make older state appear to need a new resource.

Use a `removed` block when intentionally removing a resource from configuration while controlling whether Terraform destroys the remote object:

```hcl
removed {
  from = aws_s3_bucket.legacy

  lifecycle {
    destroy = false
  }
}
```

With `destroy = false`, Terraform forgets the binding while leaving the remote object in place; another owner or a later import should be planned. Without this setting, removal can destroy the object. Review the plan and ensure another system has explicit ownership before relinquishing it.

`moved` blocks are not a general cross-state transfer mechanism. For a transfer between states, coordinate a freeze and use a deliberate remove/import or supported state migration process, avoiding dual ownership. Provider aliases, workspace, and backend selection must be checked before refactoring.

**Pitfalls:** direct address changes without a move can cause destroy/create. `removed` does not mean the object is safe or unowned; it only changes Terraform's relationship to it. Do not delete the old declaration before considering all deployed states.

**References:** [Moved blocks](https://developer.hashicorp.com/terraform/language/moved), [Removed blocks](https://developer.hashicorp.com/terraform/language/resources/syntax#removing-resources), [State refactoring](https://developer.hashicorp.com/terraform/tutorials/configuration-language/move-config).
