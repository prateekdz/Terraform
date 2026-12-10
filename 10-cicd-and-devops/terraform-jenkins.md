# Terraform with Jenkins

A Jenkins pipeline should use an ephemeral workspace, credential isolation, and separate plan/approve/apply stages. Prefer short-lived cloud role assumptions and Jenkins `withCredentials` for non-credential configuration boundaries; do not echo credentials.

## Declarative pipeline

```groovy
pipeline {
  agent any

  options {
    disableConcurrentBuilds()
    timestamps()
  }

  environment {
    TF_IN_AUTOMATION = '1'
  }

  stages {
    stage('Checkout') {
      steps {
        checkout scm
      }
    }

    stage('Toolchain') {
      steps {
        sh '''
          terraform version
          terraform fmt -check -recursive
        '''
      }
    }

    stage('Init and validate') {
      steps {
        sh '''
          terraform init -input=false -reconfigure
          terraform validate
          terraform plan -input=false -lock=true -out=tfplan
        '''
        archiveArtifacts artifacts: 'tfplan', fingerprint: true
      }
    }

    stage('Review') {
      steps {
        sh 'terraform show -no-color tfplan'
        input(
          message: 'Approve plan for the target environment?',
          submitterParameter: 'APPROVER'
        )
      }
    }

    stage('Apply') {
      when {
        allOf {
          branch 'main'
          expression { currentBuild.currentResult == null || currentBuild.currentResult == 'SUCCESS' }
        }
      }
      steps {
        sh 'terraform apply -input=false -lock=true -lock-timeout=5m tfplan'
      }
    }
  }

  post {
    always {
      sh 'rm -f tfplan'
    }
  }
}
```

This example applies only to `main`, but production Jenkins systems should use controller-side folder/job restrictions, protected branch policy, and a dedicated deployment agent. A PR may run formatting and validation, but it must use read-only credentials and must not reach the approval or apply stage.

## Credential design

- Install Terraform 1.17.3 through a reviewed, signed tool installer or container image.
- For AWS, use Jenkins credential binding plus an OIDC web identity role, or an instance role whose trust and permissions are limited to the Jenkins agent. Avoid long-lived access keys.
- For Azure, prefer workload identity federation or a Jenkins credentialed managed identity; never export service principal secrets into the build log.
- For GCP, use Workload Identity Federation from the Jenkins host/runner; do not store a service account key JSON.
- Keep backend credentials read/write only in the apply agent or use an identity whose plan role has read-only state and apply role has write state.

## Artifact protection

Jenkins `archiveArtifacts` is not an integrity boundary. In production:

- Archive under a uniquely named build ID.
- Restrict artifact download and replay permissions.
- Verify source commit and file checksum when promoting the plan.
- Recreate the plan only after approval rather than relying on an old plan, or cryptographically bind plan artifact and commit.
- Store plan output in controlled storage with expiration and redact secrets.
- Never copy state or plan artifacts between untrusted and privileged agents.

Reference: [Jenkins pipeline syntax](https://www.jenkins.io/doc/book/pipeline/syntax/) and [Jenkins credentials](https://www.jenkins.io/doc/book/using/using-credentials/).
