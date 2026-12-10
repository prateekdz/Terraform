# Subnets

A subnet divides a VPC into routing and address-allocation units inside one Availability Zone. Terraform can create public and private subnets with separate route tables and availability-zone selections.

```hcl
variable "availability_zones" {
  type    = list(string)
  default = ["us-east-2a", "us-east-2b"]
}

resource "aws_subnet" "public" {
  for_each = {
    public-a = { az = var.availability_zones[0], cidr = "10.40.0.0/24" }
    public-b = { az = var.availability_zones[1], cidr = "10.40.1.0/24" }
  }

  vpc_id                  = aws_vpc.main.id
  availability_zone       = each.value.az
  cidr_block              = each.value.cidr
  map_public_ip_on_launch = false

  tags = {
    Name = each.key
    Tier = "public"
  }
}
```

Do not enable `map_public_ip_on_launch` only to make a public instance accessible; place internet-facing interfaces in a load balancer or a deliberately configured host, assign no public address unless required, and prefer private origins.

```hcl
resource "aws_subnet" "private" {
  for_each = {
    private-a = { az = var.availability_zones[0], cidr = "10.40.10.0/24" }
    private-b = { az = var.availability_zones[1], cidr = "10.40.11.0/24" }
  }

  vpc_id            = aws_vpc.main.id
  availability_zone = each.value.az
  cidr_block        = each.value.cidr

  tags = {
    Name = each.key
    Tier = "private"
  }
}
```

## Design notes

- Each subnet belongs to exactly one Availability Zone.
- Publicness is not a property of a subnet; it is a combination of route tables, public IP behavior, and security controls.
- Keep database subnets private and place load balancer nodes in public or appropriately shared subnets.
- Use separate private subnets for RDS multi-AZ where a subnet group requires at least two zones.
- AWS reserves five addresses in every IPv4 subnet.
- A CIDR can be added only to a VPC CIDR range and cannot overlap other associated ranges.

Use `aws_availability_zones` to discover account-valid zones when appropriate, but be aware that zone letters/names and account mappings differ.

**Cost and cleanup:** Subnets and route-table membership do not normally add a separate charge. NAT gateways, EC2, load balancers, RDS, EKS, endpoints, and traffic do. Destroying subnets fails while dependencies remain; remove and disassociate dependent resources first.

**References:** [Subnet documentation](https://docs.aws.amazon.com/vpc/latest/userguide/configure-subnets.html), [Subnet resource](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/subnet), [IPv4 subnet sizing](https://docs.aws.amazon.com/vpc/latest/userguide/subnet-sizing.html).
