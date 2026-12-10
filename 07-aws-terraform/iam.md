# IAM

AWS Identity and Access Management (IAM) controls who or what can perform actions on AWS resources. Terraform can manage users, groups, roles, and policies, but IAM is not a place to put credentials or broad grants for convenience.

## Trust and permission policies

A **trust policy** identifies principals allowed to assume a role. It is attached to the role and answers “who may assume me?” A **permissions policy** answers “what may this identity do?” within a session or as an identity. Both matter: an identity must be allowed to assume a role, and the role must allow the needed actions on allowed resources.

Example trust policy for an EC2 role:

```json
{
  "Version": "2012-10-17",
  "Statement": [{
    "Effect": "Allow",
    "Principal": {"Service": "ec2.amazonaws.com"},
    "Action": "sts:AssumeRole"
  }]
}
```

An IAM role is the normal credential mechanism for EC2, ECS, Lambda, EKS pods, and CI/CD. Avoid creating a programmatic user with long-lived access keys unless no workload identity is available.

```hcl
data "aws_iam_policy_document" "ec2_trust" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRole"]
    principals {
      type        = "Service"
      identifiers = ["ec2.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "app" {
  name               = "learning-app-role"
  assume_role_policy = data.aws_iam_policy_document.ec2_trust.json
}

resource "aws_iam_instance_profile" "app" {
  name = "learning-app-profile"
  role = aws_iam_role.app.name
}
```

## Scoped permissions

Grant actions and resource ARNs to the smallest scope and use conditions for region, account, tags, encryption, and session context. A permissions policy can be built as data:

```hcl
data "aws_iam_policy_document" "app" {
  statement {
    sid       = "ReadApprovedBucketObjects"
    effect    = "Allow"
    actions   = ["s3:GetObject"]
    resources = ["arn:aws:s3:::example-approved-bucket/*"]

    condition {
      test     = "StringEquals"
      variable = "s3:ExistingObjectTag/Classification"
      values   = ["public-learning"]
    }
  }
}
```

Replace the example ARN and condition with your approved naming and governance model. AWS also evaluates service control policies, permission boundaries, resource policies, session policies, and explicit denies. A Terraform plan is not proof of effective permissions.

## PassRole

To create or update a service configuration that assigns a role, the caller needs `iam:PassRole` for only the role it may pass, usually as a resource ARN plus `iam:PassedToService` or another appropriate condition. It is separate from the role's own permissions:

```hcl
data "aws_iam_policy_document" "deployment" {
  statement {
    sid       = "PassApprovedAppRole"
    effect    = "Allow"
    actions   = ["iam:PassRole"]
    resources = [aws_iam_role.app.arn]

    condition {
      test     = "StringEquals"
      variable = "iam:PassedToService"
      values   = ["ec2.amazonaws.com"]
    }
  }
}
```

Never include `Action = "*"` and `Resource = "*"` in learning or production policy examples. That pattern is an unsafe anti-pattern that grants broad permissions and bypasses least privilege.

**Cost and cleanup:** IAM resources, most policies, and roles usually do not generate usage charges, but misuse can enable expensive resources. Remove roles and policies no longer in use and detach from non-Terraform resources before destruction.

**References:** [IAM](https://docs.aws.amazon.com/IAM/latest/UserGuide/introduction.html), [Role trust policies](https://docs.aws.amazon.com/IAM/latest/UserGuide/id_roles_terms-and-concepts.html), [PassRole](https://docs.aws.amazon.com/IAM/latest/UserGuide/id_roles_use_passrole.html), [AWS IAM with Terraform](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role).
