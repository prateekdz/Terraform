# Route tables

A route table contains destination CIDRs and targets. It controls where packets leave a VPC interface. Associate subnets explicitly with route tables; a subnet's route table association determines routing behavior.

```hcl
resource "aws_route_table" "public" {
  vpc_id = aws_vpc.main.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.main.id
  }

  tags = { Name = "public" }
}

resource "aws_route_table_association" "public" {
  for_each       = aws_subnet.public
  subnet_id      = each.value.id
  route_table_id = aws_route_table.public.id
}
```

A private route table normally sends the internet path through a NAT gateway or a controlled appliance/endpoints; it does not send traffic to an internet gateway. For local VPC connectivity, AWS creates a local route automatically.

```hcl
resource "aws_route_table" "private" {
  vpc_id = aws_vpc.main.id

  route {
    cidr_block     = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.main.id
  }

  tags = { Name = "private" }
}
```

When adding routes, prefer resource dependency arguments where Terraform would otherwise need to infer an edge. The AWS provider resource has an important in-place behavior detail: `aws_route_table` can include routes, and `aws_route` is useful when route ownership or complex lifecycle management requires a separate resource.

For route targeting and state, use:

- `gateway_id` for an internet gateway or VPN gateway.
- `nat_gateway_id` for managed NAT.
- `transit_gateway_id` for connected networks.
- `vpc_peering_connection_id` for peering.
- `network_interface_id` only for a purpose-built appliance interface.
- `vpc_endpoint_id` for Gateway Endpoints, if represented by route configuration.

Do not reuse public route tables for private subnets merely to shorten examples. Remove routes and associations that are not needed; least network exposure is also least cost and risk.

**Cost and cleanup:** Route tables and associations usually have no separate hourly charge. NAT gateways, transit gateways, peering traffic, VPNs, and data transfer can be significant. Remove route associations and routes before deleting gateways or destroying the VPC.

**References:** [Route tables](https://docs.aws.amazon.com/vpc/latest/userguide/VPC_Route_Tables.html), [Route table resource](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/route_table), [Route resource](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/route).
