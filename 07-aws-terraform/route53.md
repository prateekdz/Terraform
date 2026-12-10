# Route 53

Amazon Route 53 provides DNS, domain registration, health checks, and traffic routing. Terraform can manage hosted zones and records with explicit ownership to prevent overlapping automation.

```hcl
resource "aws_route53_zone" "learning" {
  name = "learning.example.com"

  tags = { Environment = "learning" }
}

resource "aws_route53_record" "app" {
  zone_id = aws_route53_zone.learning.zone_id
  name    = "app.learning.example.com"
  type    = "A"

  alias {
    name                   = aws_lb.app.dns_name
    zone_id                = aws_lb.app.zone_id
    evaluate_target_health = true
  }
}
```

Replace `learning.example.com` with a domain you control. An alias A record targets AWS resources such as ALBs and avoids a normal DNS lookup to their changing addresses.

## Hosted-zone ownership

Public hosted zones and records are not isolated by route-table or VPC boundaries. Private hosted zones can be associated with VPCs. Separate domains or zones for environment ownership and delegate subdomains when possible.

Use CAA, DNSSEC, and certificate records according to domain and registrar requirements:

```hcl
resource "aws_route53_record" "caa" {
  zone_id = aws_route53_zone.learning.zone_id
  name    = aws_route53_zone.learning.name
  type    = "CAA"
  ttl     = 300
  records = ["0 issue \"amazon.com\""]
}
```

`amazon.com` is a policy example only; list certificate authorities intentionally approved by your organization.

## Safety

- Preview name changes and deletions; a typo can change production reachability.
- Protect NS and SOA records in delegated zones.
- Use `allow_overwrite` sparingly.
- Limit DNSSEC and registrar automation privileges.
- Record TTL changes and staged migration plans.
- Health checks can trigger active traffic routing and incur cost.

**Cost and cleanup:** Route 53 hosted zones, queries, health checks, domain registration/renewal, resolver endpoints, traffic flow, and logging can be billable. Destroy test records and hosted zones only after removing NS delegation; deleting a domain or registrar record may have different service and billing consequences.

**References:** [Route 53](https://docs.aws.amazon.com/Route53/latest/DeveloperGuide/Welcome.html), [Hosted zone resource](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/route53_zone), [Alias records](https://docs.aws.amazon.com/Route53/latest/DeveloperGuide/resource-record-sets-choicing-value-alias.html).
