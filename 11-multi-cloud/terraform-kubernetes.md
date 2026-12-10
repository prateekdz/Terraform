# Terraform for Kubernetes

Terraform can provision Kubernetes API objects with the Kubernetes provider and create clusters with cloud-specific providers. Keep cluster lifecycle and workload objects in separate states when they need different identities or approval scopes.

## Providers

```hcl
terraform {
  required_providers {
    kubernetes = {
      source  = "hashicorp/kubernetes"
      version = "~> 2.38"
    }
  }
}

provider "kubernetes" {
  config_path = var.kubeconfig_path
}
```

Pin the provider, but verify Kubernetes API version compatibility in CI. Kubernetes provider behavior may differ across cluster versions and API discovery. Use a separate `helm` provider only for Helm lifecycle, with chart version and values pinned.

## Identity

Prefer short-lived cluster credentials:

- AWS EKS: use an identity federated to assume an approved role, then kubeconfig from AWS IAM authentication.
- Azure AKS: use workload identity/managed identity or an explicitly scoped cluster role.
- GCP GKE: use WIF or a scoped Google identity and cluster credentials.
- On-premises: use a service account or workload identity specifically for Terraform.

The CI identity may have cloud permissions to obtain credentials but should have Kubernetes RBAC limited to namespaces and resources in scope. Avoid cluster-admin for normal apply jobs.

## State boundaries

Split:

1. Cluster provisioning and node pools.
2. Shared cluster services such as controllers and policies.
3. Application namespaces and workloads.

Each boundary should use remote state and can have distinct backup/recovery and approval controls. Kubernetes resources may manage external infrastructure through operators; their state and provider behavior belong in a documented ownership boundary.

## Example resource

```hcl
resource "kubernetes_namespace_v1" "app" {
  metadata {
    name = "payments"
  }
}

resource "kubernetes_role_v1" "reader" {
  metadata {
    name      = "reader"
    namespace = kubernetes_namespace_v1.app.metadata[0].name
  }

  rule {
    api_groups = [""]
    resources  = ["pods", "services"]
    verbs      = ["get", "list", "watch"]
  }
}
```

For sensitive Kubernetes values, do not place raw secrets in module variables or state. Use a platform secret manager and workload identity, or restrict and encrypt Kubernetes state and provider data.

## Safe workflow

```bash
terraform fmt -check -recursive
terraform init -input=false -reconfigure
terraform validate
terraform plan -input=false -lock=true -out=kube.tfplan
terraform apply -input=false -lock=true kube.tfplan
```

Use server-side apply only after an ownership strategy; fields may conflict when a controller also manages them. Refresh cluster plans before approval and verify no manual `kubectl` changes are managed out-of-band.

Reference: [Kubernetes provider](https://registry.terraform.io/providers/hashicorp/kubernetes/latest/docs), [Helm provider](https://registry.terraform.io/providers/hashicorp/helm/latest/docs), [Terraform Kubernetes tutorial](https://developer.hashicorp.com/terraform/tutorials/kubernetes).
