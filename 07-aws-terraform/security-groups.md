# Security groups

Security groups are stateful virtual firewalls attached to network interfaces. If no explicit inbound rule exists, inbound traffic is denied; return traffic for allowed outbound or inbound connections is allowed by state tracking.

```hcl
resource "aws_security_group" "app" {
  name        = "learning-app"
  description = "Application traffic"
  vpc_id      = aws_vpc.main.id

  tags = { Name = "learning-app" }
}

resource "aws_vpc_security_group_ingress_rule" "app_https" {
  security_group_id            = aws_security_group.app.id
  referenced_security_group_id = aws_security_group.lb.id
  from_port                    = 443
  to_port                      = 443
  ip_protocol                  = "tcp"
  description                  = "HTTPS from load balancer"
}

resource "aws_vpc_security_group_egress_rule" "app_https" {
  security_group_id = aws_security_group.app.id
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 443
  to_port           = 443
  ip_protocol       = "tcp"
  description       = "Required package/API egress"
}
```

AWS provider 6 supports separate `aws_vpc_security_group_ingress_rule` and `egress_rule` resources. They avoid mixing ingress and egress and permit stable one-rule-per-resource management. For compatibility, provider 6 also exposes older inline attributes, but separate resources are clearer for review.

## Least network exposure

Prefer source security-group references over broad CIDRs:

- Load balancer → application on approved TCP ports.
- Application → database on the database port.
- Bastion/session tooling → approved management endpoints only.
- Never expose database or management ports to `0.0.0.0/0`.
- Avoid using `description = "Allow all"` or empty source constraints.

An IPv6 public source should use `cidr_ipv6`; do not accidentally rely on `cidr_ipv4 = "0.0.0.0/0"`.

Egress is also a security control. An application that needs only a private endpoint and an internal DNS response should not automatically receive all internet TCP/UDP. Some AWS endpoint and DNS dependencies require explicit testing.

## References and cleanup

Multiple attachments can block security-group deletion, and an internet/NAT path does not make a security-group rule safe. Inspect references in EC2, RDS, load balancers, EKS nodes/pods, and VPC endpoints. Remove traffic rules that no longer serve verified dependencies before deleting the security group.

**Cost:** Security groups themselves generally have no hourly charge, but attached resource traffic and compute are billable. Cloud Watch flow logs are separately charged.

**References:** [Security groups for VPC](https://docs.aws.amazon.com/vpc/latest/userguide/vpc-security-groups.html), [Security group resource](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/security_group), [VPC ingress rule resource](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/vpc_security_group_ingress_rule).
