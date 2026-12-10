# NAT gateway

A NAT gateway lets private-subnet resources initiate IPv4 traffic to the internet without directly receiving unsolicited inbound connections. It requires an Elastic IP and placement in a public subnet with a route to an internet gateway.

```hcl
resource "aws_eip" "nat" {
  domain = "vpc"

  tags = { Name = "learning-nat" }
}

resource "aws_nat_gateway" "main" {
  allocation_id = aws_eip.nat.id
  subnet_id     = aws_subnet.public["public-a"].id

  connectivity_type = "public"

  depends_on = [aws_internet_gateway.main]

  tags = { Name = "learning-main" }
}
```

Then route private subnet IPv4 default traffic to this gateway:

```hcl
resource "aws_route" "private_internet" {
  route_table_id         = aws_route_table.private.id
  destination_cidr_block = "0.0.0.0/0"
  nat_gateway_id         = aws_nat_gateway.main.id
}
```

## Availability and alternatives

A NAT gateway in one AZ is a regional AWS service implementation but is not automatically redundant across zones. For production, create a NAT gateway in each public AZ and associate private subnets in that AZ to avoid cross-zone failure paths and perhaps cross-AZ charges.

Alternative options include NAT instances, but they require patching, scaling, routing, and monitoring. AWS VPC endpoints can avoid NAT traffic for supported services. Not every AWS API or package repository is covered by endpoints, so test the required destinations.

## Security and operations

- Keep the NAT gateway in a public subnet only as an infrastructure hop.
- Security groups apply to instances, not the NAT gateway itself.
- Use route tables and NACLs for intended reachability.
- Monitor bytes processed and connection health.
- Reduce outbound traffic, data processing, and accidental internet dependencies.
- VPC Flow Logs do not replace CloudWatch/application logging.

**Cost warning:** NAT gateways are **billable** hourly and per GB processed, and cross-AZ/data-transfer costs may apply. Elastic IPs should not be left unattached or use unrelated EC2 addresses. Delete routes and the NAT gateway before release, disassociate/remove dependent resources, and verify no surprise inbound/outbound traffic remains.

**Cleanup:** `terraform destroy` can require the NAT gateway to finish deletion. Verify that no route or dependent association is blocking removal, and allow AWS billing to reflect final hours.

**References:** [NAT gateways](https://docs.aws.amazon.com/vpc/latest/userguide/vpc-nat-gateway.html), [NAT gateway resource](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/nat_gateway), [VPC endpoints](https://docs.aws.amazon.com/vpc/latest/privatelink/vpc-endpoints.html).
