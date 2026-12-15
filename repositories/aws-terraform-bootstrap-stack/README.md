# AWS Terraform bootstrap stack

This repository contains the first Terraform stack students run in the AWS account.

It creates the shared infrastructure required by the rest of the tutorial:

- S3 bucket for Terraform remote state
- S3 bucket for packaged Terraform modules
- GitHub OIDC identity provider
- IAM role for GitHub Actions

It intentionally keeps the workflow visible. Students run this stack locally first, inspect the created infrastructure, then migrate the stack state into the S3 backend and use GitHub Actions for later Terraform operations.

## Architecture

![Bootstrap architecture](./diagram.png)

## Why this stack exists

Terraform needs remote state storage and GitHub Actions needs AWS access before the normal CI/CD workflow can run. This stack provides those account-level building blocks.

The first run uses a temporary local AWS credential because GitHub OIDC does not exist yet. After the stack creates the OIDC provider and IAM role, GitHub Actions can assume that role without long-lived AWS access keys.

## What this stack creates

### S3 state bucket

The state bucket stores Terraform state files for this template.

The bucket is configured with:

- versioning
- server-side encryption
- lifecycle management for noncurrent versions
- destroy protection through Terraform `prevent_destroy`

Terraform state locking uses the S3 backend lockfile feature:

```hcl
use_lockfile = true
```

There is no DynamoDB lock table in this version of the template.

### S3 modules bucket

The modules bucket stores published Terraform modules.

The `tfmod-aws-sqs-queue` repository publishes its `module/` directory as ZIP artifacts in this bucket. The example queue stack consumes the ZIP artifact directly from an S3 URL, for example:

```hcl
source = "s3::https://PLACEHOLDER_S3_MODULES_BUCKET.s3.PLACEHOLDER_AWS_REGION.amazonaws.com/tfmod-aws-sqs-queue/latest.zip"
```

This keeps module distribution explicit and inspectable while using Terraform S3 module sources that point at archive objects.

### GitHub OIDC provider and IAM role

The stack creates an IAM OIDC identity provider for GitHub Actions and an IAM role named:

```text
github-actions-admin-role
```

The reusable workflows assume this role through GitHub OIDC. This removes the need for long-lived AWS access keys in GitHub.

Before running the bootstrap stack, replace both GitHub owner placeholders:

- `PLACEHOLDER_GITHUB_USER_IDENTIFIER`: GitHub user or organization login.
- `PLACEHOLDER_GITHUB_OWNER_ID`: numeric ID of the same user or organization.

The IAM trust policy supports legacy and immutable OIDC subject formats. The immutable format includes numeric owner and repository IDs. The module requires the owner ID while retaining wildcard repository matching.

See the [GitHub OIDC reference](https://docs.github.com/en/actions/reference/security/oidc#immutable-subject-claims) for details.

## Local bootstrap phase

From this repository directory:

```bash
terraform init
terraform plan
terraform apply
```

This local phase creates the S3 buckets and GitHub OIDC resources.

## Remote state migration

After the first apply, uncomment the backend block in `backend.tf`:

```hcl
terraform {
  backend "s3" {
    bucket       = "PLACEHOLDER_S3_BACKEND_BUCKET"
    key          = "terraform-backend-infra/terraform.tfstate"
    region       = "PLACEHOLDER_AWS_REGION"
    use_lockfile = true
    encrypt      = true
  }
}
```

Then run:

```bash
terraform init
```

Approve the state migration when prompted.

## GitHub Actions phase

After the repository is pushed to GitHub, the local bootstrap path is no longer the primary workflow.

The repository workflow behaves as follows:

| Trigger | Terraform action |
|---|---|
| `push` | `plan` |
| manual dispatch with `plan` | `plan` |
| manual dispatch with `apply` | `apply` |
| manual dispatch with `destroy` | `destroy` |

The push-triggered plan provides feedback without changing infrastructure. `apply` and `destroy` remain manual operations.

## Version requirements

This repository pins:

- Terraform CLI: `1.15.3`
- AWS provider: `6.44.0`

The devcontainer installs Terraform CLI `1.15.3` explicitly.
