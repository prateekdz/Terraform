# CloudWatch

Amazon CloudWatch collects metrics, logs, alarms, dashboards, synthetics, and application insights. Terraform should define log groups, retention, encryption, metric filters, and alarms with cost and access controls.

```hcl
resource "aws_cloudwatch_log_group" "app" {
  name              = "/learning/app"
  retention_in_days = 30
  kms_key_id        = aws_kms_key.logs.arn

  tags = { ManagedBy = "Terraform" }
}
```

A log group KMS key requires matching key policy and AWS service permissions. Never log tokens, secrets, full payment data, or unnecessary personal information. Use structured logs and explicit fields.

## Alarms

```hcl
resource "aws_cloudwatch_metric_alarm" "cpu" {
  alarm_name          = "learning-app-high-cpu"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 2
  metric_name         = "CPUUtilization"
  namespace           = "AWS/EC2"
  period              = 300
  statistic           = "Average"
  threshold           = 80

  dimensions = {
    AutoScalingGroupName = aws_autoscaling_group.app.name
  }

  alarm_actions = [aws_sns_topic.operations.arn]
  ok_actions    = [aws_sns_topic.operations.arn]
}
```

An alarm is not an incident runbook. Define ownership, paging behavior, recovery checks, and noise suppression. SNS and notification delivery can incur additional charges or require external subscription verification.

## Metric and log security

- Restrict log-read permissions using IAM and resource policies.
- Encrypt log groups with KMS where required.
- Set retention; avoid indefinite retention in development.
- Exclude secrets using application redaction and AWS source filters.
- Protect CloudWatch dashboards and alarms from account-wide exposure.
- Export, archive, or analyze logs only through approved destinations.

CloudTrail and AWS Config have separate retention and control responsibilities. CloudWatch dashboards may reveal infrastructure names and tags.

**Cost and cleanup:** Ingestion, archive, scans, custom metrics, alarms, dashboards, Insights queries, SNS, X-Ray, and log retention can be billable. Delete test alarms, dashboards, metric filters, log streams/groups, and subscriptions. Export and remove stored evidence only when retention policies permit.

**References:** [CloudWatch](https://docs.aws.amazon.com/AmazonCloudWatch/latest/monitoring/WhatIsCloudWatch.html), [Log group resource](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/cloudwatch_log_group), [Metric alarm resource](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/cloudwatch_metric_alarm).
