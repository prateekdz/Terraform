# VPC

An Amazon Virtual Private Cloud (VPC) is an isolated virtual network with a customer-chosen IPv4/IPv6 address space. Split addresses across availability zones and design routes for a small public tier and private application/data tiers.

```hcl
resource "aws_vpc" "main" {
  cidr_block           = "10.40.0.0/16"
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name = "learning-main"
  }
}
```

`enable_dns_support` and `enable_dns_hostnames` support private AWS and EC2 DNS behavior. Reserve CIDRs for growth and avoid overlapping with on-premises or peered networks.

## Availability and routing

A basic two-zone design might use public subnets for load balancers and private subnets for applications and databases:

```text
10.40.0.0/16
├── 10.40.0.0/24  public-a
├── 10.40.1.0/24  public-b
├── 10.40.10.0/24 private-a
└── 10.40.11.0/24 private-b
```

AWS reserves the network address, VPC router address, DNS address, and broadcast address in each subnet. Account for those five addresses and subnet growth when allocating CIDRs. Use `aws_availability_zones` data only for zones available to the account and region.

## Network controls

Combine defense in depth:

- Security groups act as stateful, instance or interface-level firewalls.
- Network ACLs provide optional stateless subnet boundaries.
- Route tables determine destination paths.
- VPC endpoints can keep traffic to AWS services off the public internet.
- Flow Logs record IP traffic metadata for diagnosis and auditing.

Enable flow logs to a bucket or CloudWatch Logs destination only after planning retention and access. CloudWatch Logs and S3 storage can incur charges, and log data may reveal network details.

## Cost and cleanup

The VPC, subnets, route tables, and security groups themselves are usually not hourly charges, but internet access, NAT gateways, endpoints, traffic processing, flow logs, and attached compute/data services can be billable. Delete every dependent resource before destroying the VPC. Reverse dependency order and inspect `terraform plan -destroy` before confirmation.

**References:** [VPC documentation](https://docs.aws.amazon.com/vpc/latest/userguide/what-is-amazon-vpc.html), [VPC resource](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/vpc), [CIDR planning](https://docs.aws.amazon.com/vpc/latest/userguide/vpc-cidr-blocks.html).
