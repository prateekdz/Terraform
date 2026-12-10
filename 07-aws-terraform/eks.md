# EKS

Amazon EKS runs Kubernetes control-plane infrastructure managed by AWS. Terraform creates the cluster, IAM roles, node groups or managed capacity, networking, add-ons, and, where appropriate, Kubernetes resources. EKS and EC2 nodes, load balancers, storage, NAT, and logs are billable.

```hcl
resource "aws_eks_cluster" "main" {
  name     = "learning-cluster"
  role_arn = aws_iam_role.eks_cluster.arn
  version  = "1.33"

  vpc_config {
    subnet_ids              = [aws_subnet.private["private-a"].id, aws_subnet.private["private-b"].id]
    endpoint_private_access = true
    endpoint_public_access  = false
  }

  access_config {
    authentication_mode                         = "API"
    bootstrap_cluster_creator_admin_permissions = false
  }

  enabled_cluster_log_types = ["api", "audit", "authenticator"]
}
```

Do not set public endpoint access by default. Private endpoint access requires an approved management path such as VPN, Direct Connect, or a bastion/runner. API authentication and Kubernetes RBAC both control access.

## IAM and workload identity

EKS cluster and node roles are distinct from application pod roles:

- Cluster role allows AWS services to manage the cluster.
- Node role allows EC2 nodes to join and use AWS services.
- Pod identity or IRSA grants an application service account a scoped IAM role.
- Kubernetes `RoleBinding`/`ClusterRoleBinding` grants Kubernetes API access.

Trust and permission policies must be reviewed for Pod Identity or IRSA. Configure `iam:PassRole` only for an automation actor that must assign an approved role, and scope `iam:PassedToService` to `pods.eks.amazonaws.com` or `sts.amazonaws.com` where appropriate.

```hcl
resource "aws_eks_node_group" "main" {
  cluster_name    = aws_eks_cluster.main.name
  node_group_name = "learning-workers"
  node_role_arn   = aws_iam_role.eks_nodes.arn
  subnet_ids      = [aws_subnet.private["private-a"].id, aws_subnet.private["private-b"].id]

  instance_types = ["t3.medium"]
  disk_size      = 20

  scaling_config {
    desired_size = 2
    max_size     = 3
    min_size     = 1
  }
}
```

## Security and operations

- Encrypt Kubernetes secrets at rest with AWS KMS.
- Use network policies and narrow service load balancer/security-group exposure.
- Pin add-on and node AMI versions and follow supported Kubernetes upgrade order.
- Send control-plane and application logs to access-controlled encrypted destinations with retention.
- Use metrics, pod disruption budgets, and resource requests/limits.
- Test upgrades and disaster recovery in a nonproduction account.

**Cost and cleanup:** EKS cluster, nodes, storage, load balancers, NAT/data transfer, observability, and add-on services create recurring charges. Remove Kubernetes Ingress/LoadBalancer Services and PersistentVolumes that Terraform may not own, then destroy nodes and cluster. Delete CloudWatch log groups and snapshots, and verify no orphaned ELBs or EBS volumes.

**References:** [EKS](https://docs.aws.amazon.com/eks/latest/userguide/what-is-eks.html), [EKS cluster resource](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/eks_cluster), [Pod Identity](https://docs.aws.amazon.com/eks/latest/userguide/pod-identities.html), [EKS best practices](https://docs.aws.amazon.com/eks/latest/best-practices/introduction.html).
