# Load balancers

Elastic Load Balancing distributes traffic across targets. Terraform resources separate the load balancer, listeners, target groups, and target registration. An Application Load Balancer (ALB) operates at HTTP/HTTPS; Network Load Balancers operate at lower network layers.

```hcl
resource "aws_lb" "app" {
  name               = "learning-app"
  internal           = true
  load_balancer_type = "application"
  security_groups    = [aws_security_group.lb.id]
  subnets            = [aws_subnet.public["public-a"].id, aws_subnet.public["public-b"].id]

  drop_invalid_header_fields = true
  enable_deletion_protection = true
}

resource "aws_lb_target_group" "app" {
  name     = "learning-app"
  port     = 8080
  protocol = "HTTP"
  vpc_id   = aws_vpc.main.id

  health_check {
    enabled             = true
    path                = "/health"
    matcher             = "200-299"
    healthy_threshold   = 2
    unhealthy_threshold = 2
  }
}
```

Use separate security groups for the load balancer and targets. For an internet-facing ALB, listener 80 can redirect to 443, and the ALB should allow 443 from approved CIDRs. Backend traffic should use its dedicated target port and source security-group reference.

```hcl
resource "aws_lb_listener" "https" {
  load_balancer_arn = aws_lb.app.arn
  port              = 443
  protocol          = "HTTPS"
  ssl_policy        = "ELBSecurityPolicy-TLS13-1-2-2021-06"
  certificate_arn   = aws_acm_certificate.app.arn

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.app.arn
  }
}
```

An ACM certificate must be in the load balancer region and attached for the domain. Validate DNS or email ownership before production. Configure access logs only after choosing an encrypted S3 bucket and retention policy.

## TLS and routing

- Terminate TLS at the load balancer or maintain re-encrypted backend TLS according to the threat model.
- Redirect HTTP rather than accepting plaintext content.
- Use listener rules and host/path conditions for controlled routing.
- Health-check dedicated endpoints that verify only availability of the expected dependency.
- Enable deletion protection and terminate an infrastructure change review before disabling it.

**Cost and cleanup:** Load balancers are hourly and data-processed billable. Provisioned capacity/LCU/NLCU, cross-zone traffic, endpoint traffic, TLS, and WAF may add charges. Remove listeners and target associations, disable deletion protection deliberately, and destroy the load balancer and target groups. Remove orphaned target registrations and DNS records.

**References:** [Elastic Load Balancing](https://docs.aws.amazon.com/elasticloadbalancing/latest/userguide/what-is-load-balancing.html), [ALB resource](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/lb), [Listener resource](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/lb_listener), [ACM](https://docs.aws.amazon.com/acm/latest/userguide/acm-overview.html).
