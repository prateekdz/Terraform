# Terraform with GitLab CI

GitLab CI is suitable for a plan/approve/apply workflow when the repository has protected branches, protected environments, job-level variables, and explicit concurrency. Use GitLab OIDC or cloud workload identity rather than project long-lived keys.

## Pipeline

```yaml
stages: [validate, plan, approval, apply]

variables:
  TF_IN_AUTOMATION: "1"
  TF_VERSION: "1.17.3"

default:
  image: hashicorp/terraform:${TF_VERSION}

validate:
  stage: validate
  rules:
    - if: '$CI_PIPELINE_SOURCE == "merge_request_event"'
    - if: '$CI_COMMIT_BRANCH == $CI_DEFAULT_BRANCH'
  script:
    - terraform fmt -check -recursive
    - terraform init -backend=false
    - terraform validate

plan:
  stage: plan
  rules:
    - if: '$CI_PIPELINE_SOURCE == "merge_request_event"'
    - if: '$CI_COMMIT_BRANCH == $CI_DEFAULT_BRANCH'
  script:
    - terraform init -input=false -reconfigure
    - terraform plan -input=false -lock=true -out=$CI_PROJECT_DIR/tfplan
  artifacts:
    name: "tfplan-$CI_COMMIT_SHA"
    expire_in: 1 hour
    paths:
      - tfplan

approval:
  stage: approval
  rules:
    - if: '$CI_COMMIT_BRANCH == $CI_DEFAULT_BRANCH'
  when: manual
  allow_failure: false
  script:
    - terraform show -no-color $CI_PROJECT_DIR/tfplan

apply:
  stage: apply
  rules:
    - if: '$CI_COMMIT_BRANCH == $CI_DEFAULT_BRANCH'
  resource_group: terraform-production
  environment:
    name: production
  script:
    - terraform init -input=false -reconfigure
    - terraform apply -input=false -lock=true -lock-timeout=5m $CI_PROJECT_DIR/tfplan
```

The MR pipeline gets no deployment job. Restrict apply variables to protected production tags or environments and prohibit forks from opening them. GitLab runners still need network and IAM controls; OIDC only exchanges an identity—it does not grant arbitrary infrastructure rights.

## OIDC

- Configure a role trust for `gitlab.com` or the self-hosted GitLab issuer.
- Use `aud`, project path, ref, and protected/environment claims to constrain the role.
- Request a scoped role for plan and a different role for apply.
- On AWS, use `sts:AssumeRoleWithWebIdentity`; on Azure, use workload identity federation; on GCP, use WIF.
- Disable legacy CI variables containing static cloud keys.

For GitLab MR plans, do not allow child pipelines from untrusted fork code to receive protected variables. Keep plan credentials read-only. `resource_group` serializes production Terraform jobs, preventing overlapping runs. The approval job is manual and `allow_failure: false`, while apply remains on the protected default branch.

Reference: [GitLab CI/CD](https://docs.gitlab.com/ci/), [protected environments](https://docs.gitlab.com/ci/environments/protected_environments/), [OIDC](https://docs.gitlab.com/ci/secrets/).
