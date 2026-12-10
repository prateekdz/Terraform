# EC2

Amazon EC2 provides virtual machines. For Terraform, launch templates define instance configuration and Auto Scaling or standalone instances provide lifecycle management. Avoid embedding access keys and user-data secrets.

```hcl
data "aws_ami" "amazon_linux" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-minimal-*-x86_64"]
  }
}

resource "aws_launch_template" "app" {
  name_prefix   = "learning-app-"
  image_id      = data.aws_ami.amazon_linux.id
  instance_type = "t3.micro"

  iam_instance_profile {
    name = aws_iam_instance_profile.app.name
  }

  network_interfaces {
    associate_public_ip_address = false
    security_groups             = [aws_security_group.app.id]
  }

  metadata_options {
    http_endpoint               = "enabled"
    http_tokens                 = "required"
    http_put_response_hop_limit = 1
  }

  tag_specifications {
    resource_type = "instance"
    tags = {
      Name = "learning-app"
    }
  }
}
```

IMDSv2 (`http_tokens = "required"`) is the recommended metadata setting. Session Manager can provide command access without an exposed SSH port, subject to IAM and networking/agent configuration.

## User data and disks

User data is not a secure secret store. It is visible and may be retained in instance metadata and launch configurations. Store secrets in AWS Secrets Manager or Systems Manager Parameter Store with an IAM retrieval policy, or use runtime workload identity.

Configure encryption and lifecycle:

```hcl
block_device_mappings {
  device_name = "/dev/xvda"
  ebs {
    encrypted   = true
    volume_size = 20
    volume_type = "gp3"
  }
}
```

Use account-default EBS encryption or a customer-managed AWS KMS key only when key isolation and rotation requirements justify it. AWS KMS and CloudWatch logs can add charges.

## Cost and cleanup

t3.micro or another selected instance may be billable every hour it runs, and stopped instances can still retain billable EBS volumes and Elastic IP addresses. Terminate test instances, remove EBS volumes, Elastic IPs, snapshots, AMIs, and orphaned launch templates. Confirm auto scaling groups no longer recreate instances.

**References:** [EC2](https://docs.aws.amazon.com/AWSEC2/latest/UserGuide/concepts.html), [Launch template resource](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/launch_template), [IMDS](https://docs.aws.amazon.com/AWSEC2/latest/UserGuide/configuring-instance-metadata-service.html), [Session Manager](https://docs.aws.amazon.com/systems-manager/latest/userguide/session-manager.html).
