# Provisioners

Provisioners execute scripts or commands during resource creation or destruction. They are an escape hatch, not a configuration-management system: Terraform cannot model their side effects reliably, and failures can leave a resource created while its configuration is incomplete. Prefer provider resources, cloud-init/user data, image baking, configuration-management tools, or an external deployment pipeline.

## Last-resort example

```hcl
resource "terraform_data" "bootstrap" {
  input = aws_instance.app.id

  provisioner "local-exec" {
    command = "deploy-bootstrap.ps1"

    environment = {
      INSTANCE_ID = self.input
    }
  }
}
```

`terraform_data` is a built-in lifecycle container useful for modeling local triggers without creating a remote object. A local provisioner executes on the Terraform runner, not on the target VM. `remote-exec` requires connectivity and a connection configuration, creating availability and credential risks. Never place secrets in commands that may appear in logs or process listings.

Use provisioners only when no declarative alternative exists, keep actions idempotent and narrowly scoped, and make failure and retry behavior explicit. Provisioner failures do not provide transactional rollback. `when = destroy` provisioners are skipped when the resource is tainted, and are not a dependable cleanup mechanism.

**Pitfalls:** local paths differ across developer and CI machines; remote access requires network reachability; destroy provisioners may not run on all removal paths. A provisioner can fail after infrastructure exists, so diagnose the real resource before retrying.

**References:** [Provisioners](https://developer.hashicorp.com/terraform/language/resources/provisioners/syntax), [terraform_data](https://developer.hashicorp.com/terraform/language/resources/terraform-data), [Provisioner recommendations](https://developer.hashicorp.com/terraform/language/resources/provisioners/syntax#provisioners-are-a-last-resort).
