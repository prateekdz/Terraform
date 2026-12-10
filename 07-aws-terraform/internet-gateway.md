# Internet gateway

An internet gateway provides a horizontally scaled AWS-managed target for IPv4/IPv6 internet routes. It is attached to a VPC and requires public routes plus public or Elastic IP addressing on the target resource to communicate over the public internet.

```hcl
resource "aws_internet_gateway" "main" {
  vpc_id = aws_vpc.main.id

  tags = { Name = "learning-main" }
}
```

Associate an elastic IP or public IPv4 address with a NAT gateway or EC2 interface. The internet gateway itself does not add public IPs or open security-group ports.

Create public route-table entries only for the subnets that need public internet connectivity:

```hcl
resource "aws_route" "public_internet_ipv4" {
  route_table_id         = aws_route_table.public.id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = aws_internet_gateway.main.id
}
```

For IPv6, a subnet and route can use `::/0` through the internet gateway, subject to security groups, NACLs, address assignment, and AWS account/VPC configuration.

## Security

- Keep private subnets without a default route to the internet gateway.
- Add an explicit security group allowlist, for example TCP 443 from approved CIDRs or a load balancer security group.
- Do not expose SSH, RDP, database, or management ports to `0.0.0.0/0`.
- Use AWS Network Firewall or third-party controls only where threat models require them.
- Prefer private endpoints and load balancers with narrow listener/security controls.

## Cost and cleanup

The internet gateway has no separate attachment charge, but data transfer and NAT/EC2/load-balancer resources are billable. Delete routes and detach or destroy dependent public resources before removing the gateway. Inspect every route, NAT gateway, Elastic IP, public address, and load balancer before destroy.

**References:** [Internet gateways](https://docs.aws.amazon.com/vpc/latest/userguide/VPC_Internet_Gateway.html), [Internet gateway resource](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/internet_gateway).
