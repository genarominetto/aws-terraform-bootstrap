# Terraform account bootstrap tutorial

This repository is a teaching template for bootstrapping Terraform on AWS with GitHub Actions.

The goal is not to hide the workflow. Students should see the important moving parts:

- local bootstrap execution
- an S3 remote state bucket
- S3-native state locking with Terraform lockfiles
- a Terraform modules bucket
- GitHub OIDC federation
- reusable GitHub Actions workflows
- S3-based Terraform module ZIP artifact publishing and consumption

## 1. Prerequisites

Use one AWS account and one GitHub user or organization.

Required tools:

- web browser for AWS and GitHub
- Terraform CLI `1.15.3`, either on the host or in the VS Code devcontainer under `repositories/aws-terraform-bootstrap-stack`
- AWS CLI, either on the host or in the devcontainer

Terraform configuration in this template pins:

- Terraform CLI: `1.15.3`
- AWS provider: `6.44.0`

## 2. Fill the placeholders form

File: `PLACEHOLDERS.json`

Keys:

- `PLACEHOLDER_S3_BACKEND_BUCKET`
- `PLACEHOLDER_S3_MODULES_BUCKET`
- `PLACEHOLDER_GITHUB_USER_IDENTIFIER`
- `PLACEHOLDER_GITHUB_OWNER_ID`
- `PLACEHOLDER_AWS_REGION`
- `PLACEHOLDER_AWS_ACCOUNT_ID`

Notes:

- The GitHub owner identifier is the user or organization login.
- The GitHub owner ID is its numeric account ID, not its login, repository ID, or GraphQL node ID. Open `https://api.github.com/users/OWNER` in a browser (replace `OWNER` with the login) and copy the `id` field as a quoted string into `PLACEHOLDERS.json`.
- S3 bucket names must be globally unique.
- Use a fixed personal, team, or organization prefix for the two S3 bucket names.
- There is no DynamoDB lock table placeholder. Terraform state locking uses the S3 backend `use_lockfile = true` setting.

Action:

- open `PLACEHOLDERS.json`
- set each value
- keep the file for reference while replacing placeholders

## 3. Replace placeholders in repositories

Scope:

- `repositories/aws-terraform-bootstrap-stack`
- `repositories/aws-my-example-queue`
- `repositories/tfmod-aws-sqs-queue`
- `repositories/reusable-workflows`

Action:

- search each placeholder string
- replace it with the value from `PLACEHOLDERS.json`
- confirm the search returns zero remaining matches for placeholder strings

Do not replace `PLACEHOLDER_AWS_ACCESS_KEY` or `PLACEHOLDER_AWS_SECRET_ACCESS_KEY` globally. Those values are only used in the local devcontainer credential file for the initial bootstrap phase.

## 4. Create the temporary IAM user for local bootstrap

Purpose:

- use this user only for the first local Terraform apply
- delete the user after GitHub OIDC execution works

Action in the AWS console:

- create an IAM user
- attach the `AdministratorAccess` policy
- create an access key
- store the access key ID and secret access key temporarily

This is intentionally explicit so students can see why a bootstrap credential is needed before OIDC exists.

## 5. Configure devcontainer credentials

Folder: `repositories/aws-terraform-bootstrap-stack`

File: `.devcontainer/vars.env`

Action:

- set `aws_access_key_id` with the temporary IAM user access key ID
- set `aws_secret_access_key` with the temporary IAM user secret access key
- set `aws_default_region` with the selected AWS region

In VS Code:

- open folder `repositories/aws-terraform-bootstrap-stack`
- reopen the folder in the container

In the container shell:

```bash
aws sts get-caller-identity
terraform version
```

Expected Terraform version: `1.15.3`.

## 6. Run the bootstrap stack locally

In the container or on the host:

```bash
cd repositories/aws-terraform-bootstrap-stack
terraform init
terraform plan
terraform apply
```

Result:

- creates the S3 state bucket
- creates the S3 modules bucket
- creates the GitHub OIDC provider
- creates the GitHub Actions IAM role

The bootstrap stack no longer creates a DynamoDB lock table. Terraform state locking is handled by the S3 backend lockfile feature after remote state is enabled.

## 7. Configure the bootstrap backend and migrate state

File: `repositories/aws-terraform-bootstrap-stack/backend.tf`

Action:

- uncomment the `backend "s3"` block
- set the bucket name and region with real values
- keep `use_lockfile = true`
- keep `encrypt = true`

Backend example:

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

The `key` field defines the state object path inside the S3 bucket.

Run:

```bash
terraform init
```

When Terraform asks about state migration, answer `yes`.

## 8. Push repositories to GitHub

Create repositories under `PLACEHOLDER_GITHUB_USER_IDENTIFIER` in this order:

1. `reusable-workflows`
2. `aws-terraform-bootstrap-stack`
3. `tfmod-aws-sqs-queue`
4. `aws-my-example-queue`

For each folder in `repositories`:

- initialize a Git repository
- set the remote to the matching GitHub repository
- commit files
- push to the `main` branch

## 9. Understand the GitHub workflows

`reusable-workflows` contains the shared CI/CD logic. The other repositories call those reusable workflows.

Terraform stack repositories:

| Trigger | Terraform action |
|---|---|
| `push` | `plan` |
| manual dispatch with `plan` | `plan` |
| manual dispatch with `apply` | `apply` |
| manual dispatch with `destroy` | `destroy` |

Module repository publishing packages `module/` as a ZIP archive and uploads one S3 object per published version. Date-based artifacts use `YYYY-MM-DD` in UTC.

| Event | Published module artifacts |
|---|---|
| branch push | `latest.zip`, `YYYY-MM-DD.zip` |
| Git tag push | `latest.zip`, `YYYY-MM-DD.zip`, `v1.0.0.zip` |
| manual dispatch | `latest.zip`, `YYYY-MM-DD.zip` |

Example published keys:

```text
tfmod-aws-sqs-queue/latest.zip
tfmod-aws-sqs-queue/2026-05-28.zip
tfmod-aws-sqs-queue/v1.0.0.zip
```

Terraform consumers reference the archive object directly:

```hcl
source = "s3::https://PLACEHOLDER_S3_MODULES_BUCKET.s3.PLACEHOLDER_AWS_REGION.amazonaws.com/tfmod-aws-sqs-queue/latest.zip"
```

The previous `stable` publishing path has been removed.

## 10. Run GitHub workflows

1. In `reusable-workflows`, no manual operation is required.
2. In `aws-terraform-bootstrap-stack`, pushes run `plan` automatically. Run manual `apply` after reviewing the plan.
3. In `tfmod-aws-sqs-queue`, push to publish the module ZIP artifacts to S3. Push a Git tag such as `v1.0.0` to publish `v1.0.0.zip` as well.
4. In `aws-my-example-queue`, pushes run `plan` automatically. Run manual `apply` after the module has been published.

Workflows:

- use the GitHub OIDC provider
- assume IAM role `github-actions-admin-role`
- use the S3 backend for state
- use S3-native backend lockfiles
- read the SQS module ZIP artifact from the modules bucket

## 11. Remove the temporary IAM user and secrets

After GitHub Actions workflows work:

- delete the IAM user access key
- delete the IAM user
- clean `.devcontainer/vars.env` or host credential files

From this point forward, use Terraform through GitHub Actions or through an OIDC-based local configuration.

## 12. Breaking changes from the previous template

- DynamoDB state locking is removed.
- S3 backends use `use_lockfile = true`.
- The DynamoDB lock table placeholder is removed.
- Module publishing no longer writes a `stable` path.
- Module publishing writes ZIP artifacts such as `latest.zip`, `YYYY-MM-DD.zip`, and `v1.0.0.zip` instead of expanded S3 prefix trees.
- Terraform stack repositories run `plan` automatically on push.
