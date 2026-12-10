# IAM least privilege

Least privilege means each principal receives only the permissions and conditions needed for its workload and lifecycle. It includes identity policy, resource policy, SCP, permission boundary, session policy, account, region, tag, encryption, network, and explicit deny controls.

## Build by access need

Start from the real AWS API calls emitted by a task, then narrow actions and resources. AWS services often need generated service resources in addition to direct API actions, and `Describe*` calls may require broad resource scoping depending on the API.

Use IAM policy documents instead of string interpolation:

```hcl
data "aws_iam_policy_document" "app" {
  statement {
    sid       = "ReadAppObject"
    effect    = "Allow"
    actions   = ["s3:GetObject"]
    resources = ["arn:aws:s3:::approved-app-bucket/app/*"]
  }

  statement {
    sid       = "DescribeOwnQueue"
    effect    = "Allow"
    actions   = ["sqs:GetQueueAttributes", "sqs:ReceiveMessage", "sqs:DeleteMessage"]
    resources = ["arn:aws:sqs:us-east-2:111122223333:approved-app-jobs"]
  }
}
```

Replace account, region, and bucket names with your controlled values. Observe CloudTrail and Access Analyzer to remove unused actions, but do not grant observed failed or broad calls blindly.

## Trust vs permission policies

An assume-role trust policy allows a principal to call `sts:AssumeRole`. A permission policy allows actions within a role session or identity. A role with read permissions is not assumable if its trust policy excludes the principal.

For an EC2 role, restrict trust to `ec2.amazonaws.com`. For GitHub Actions OIDC, restrict issuer/audience and subject or branch/repository claims in the trust policy. Do not rely on a repository name alone if token claims provide stronger conditions.

## PassRole

`iam:PassRole` grants permission to hand a role to an AWS service. It should name exact role ARNs and include a service condition:

```hcl
statement {
  sid       = "PassOnlyAppRoles"
  effect    = "Allow"
  actions   = ["iam:PassRole"]
  resources = ["arn:aws:iam::111122223333:role/app-*"]

  condition {
    test     = "StringEquals"
    variable = "iam:PassedToService"
    values   = ["ecs-tasks.amazonaws.com"]
  }
}
```

Scope the wildcard by path/name and account; do not allow passrole for administrator or break-glass roles. For EC2, use `ec2.amazonaws.com`; for EKS pod roles, use the appropriate Pod Identity or IRSA service principal and trust conditions.

## Unsafe anti-pattern

An explicit policy with `Action = "*"` and `Resource = "*"` is a permissive anti-pattern, never a starting template. Avoid it even for demonstrations: it grants broad access and can expose state, data, and billing resources. An AWS managed policy can also be broader than the workload needs.

**References:** [IAM best practices](https://docs.aws.amazon.com/IAM/latest/UserGuide/best-practices.html), [Policy evaluation](https://docs.aws.amazon.com/IAM/latest/UserGuide/reference_policies_evaluation-logic.html), [Access Analyzer](https://docs.aws.amazon.com/IAM/latest/UserGuide/what-is-access-analyzer.html), [PassRole](https://docs.aws.amazon.com/IAM/latest/UserGuide/id_roles_use_passrole.html).
