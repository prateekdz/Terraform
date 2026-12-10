# Auto Scaling

EC2 Auto Scaling maintains target group or capacity state by launching EC2 instances from a launch template or launch configuration. A launch template is the preferred configuration mechanism.

```hcl
resource "aws_autoscaling_group" "app" {
  name                = "learning-app"
  desired_capacity    = 2
  min_size            = 1
  max_size            = 3
  vpc_zone_identifier = [aws_subnet.private["private-a"].id, aws_subnet.private["private-b"].id]

  health_check_type         = "ELB"
  health_check_grace_period = 300

  launch_template {
    id      = aws_launch_template.app.id
    version = "$Latest"
  }

  target_group_arns = [aws_lb_target_group.app.arn]

  tag {
    key                 = "Name"
    value               = "learning-app"
    propagate_at_launch = true
  }
}
```

The ASG name and launch template version can affect replacement behavior. Pinning `$Latest` in a module may surprise users; a tested immutable launch template version is often safer. Use lifecycle and instance refresh controls for controlled rollouts.

## Scaling

Target tracking is suitable for a single capacity-driving metric, such as average CPU or ALB request count. Step and scheduled policies support more specific workload patterns. A scaling policy alone cannot distinguish application failures from capacity; combine metrics and health checks.

```hcl
resource "aws_autoscaling_policy" "cpu" {
  name                   = "learning-app-cpu"
  autoscaling_group_name = aws_autoscaling_group.app.name
  policy_type            = "TargetTrackingScaling"

  target_tracking_configuration {
    predefined_metric_specification {
      predefined_metric_type = "ASGAverageCPUUtilization"
    }
    target_value = 60
  }
}
```

Set sensible cooldowns, warm-up periods, min/max bounds, and maximum instance lifetime. Verify that scale-out is possible in each selected AZ and account quota.

## Cost and cleanup

Every running EC2 instance, attached EBS volume, load-balancer target, NAT path, and data transfer can be charged. Set `min_size = 0` only when a workload is fully safe at zero; it can leave no capacity or warm state. Before destroy, set desired/min/max to zero, stop external traffic, then destroy the ASG and launch template. Remove detached volumes and Elastic IPs.

**References:** [EC2 Auto Scaling](https://docs.aws.amazon.com/autoscaling/ec2/userguide/what-is-amazon-ec2-auto-scaling.html), [ASG resource](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/autoscaling_group), [Scaling policies](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/autoscaling_policy).
