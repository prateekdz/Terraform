# Terraform with Docker

Docker provider usage should distinguish container/image lifecycle managed by Terraform from application deployment orchestration. Terraform can manage Docker Engine objects, while Kubernetes or a managed container platform owns scaling and scheduling.

## Configuration

```hcl
terraform {
  required_version = ">= 1.17.3"

  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 3.6"
    }
  }
}

provider "docker" {}
```

Pin provider and image versions. An image tag such as `latest` is mutable and makes plans less reproducible; pin by immutable digest or release tag.

## Image and container

```hcl
resource "docker_image" "app" {
  name         = "ghcr.io/example/payments:1.4.2"
  keep_locally = false
}

resource "docker_container" "app" {
  name  = "payments"
  image = docker_image.app.image_id

  ports {
    internal = 8080
    external = 8080
  }
}
```

Do not run privileged containers, mount Docker socket credentials, expose the daemon to untrusted networks, or pass host secrets into container environment variables unless the threat model explicitly allows and encrypts them.

## CI runner

The CI runner can use Docker Engine to run the Terraform CLI, but the Docker provider should connect to an explicit daemon:

- Linux socket access is effectively privileged host access.
- Authenticate registry pulls through a short-lived token.
- Pin runner and Terraform CLI versions.
- Use read-only mounts and a non-root container when possible.
- Store state remotely, not only in the runner's local workspace.

```bash
docker run --rm \
  -v "$PWD:/workspace" \
  -w /workspace \
  hashicorp/terraform:1.17.3 fmt -check -recursive
```

Do not mount Docker socket files into a container running untrusted PR code.

## Lifecycle

Terraform Docker state records host objects and can drift if containers are changed by another tool. Use it for reproducible local/dev infrastructure or tightly controlled hosts, not for large-scale production scheduling. Managed ECS, AKS, GKE, or Kubernetes should own the runtime lifecycle when available.

## Safe workflow

```bash
terraform init -input=false -reconfigure
terraform validate
terraform plan -input=false -lock=true -out=docker.tfplan
terraform apply -input=false -lock=true docker.tfplan
```

Reference: [Docker provider](https://registry.terraform.io/providers/kreuzwerker/docker/latest/docs), [Terraform Docker tutorial](https://developer.hashicorp.com/terraform/tutorials/docker-get-started), [Docker security](https://docs.docker.com/engine/security/).
