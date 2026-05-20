# Terraform account bootstrap tutorial

This file describe sequence for dev engineer use.

## 1. Prerequisites

- use one AWS account
- use one GitHub account

Tools:

- use web browser for GitHub
- use Terraform CLI in host or use VS Code devcontainer in `repositories/aws-terraform-bootstrap-stack`

## 2. Fill placeholders form

File: `PLACEHOLDERS.json`

Keys:

- `PLACEHOLDER_S3_BACKEND_BUCKET`
- `PLACEHOLDER_DYNAMODB_LOCKS_TABLE`
- `PLACEHOLDER_S3_MODULES_BUCKET`
- `PLACEHOLDER_GITHUB_USER_IDENTIFIER`
- `PLACEHOLDER_AWS_REGION`
- `PLACEHOLDER_AWS_ACCOUNT_ID`

Note:

- It is recommended to include a common fixed prefix at the beginning of all bucket names to ensure that the bucket name is unique across AWS.

Action:

- open file
- write value for each key
- keep file for reference

## 3. Replace placeholders in repositories

Scope:

- `repositories/aws-terraform-bootstrap-stack`
- `repositories/aws-my-example-queue`
- `repositories/tfmod-aws-sqs-queue`
- `repositories/reusable-workflows`

Action:

- search each placeholder string
- replace with value from `PLACEHOLDERS.json`
- confirm search show zero matches for placeholder strings

## 4. Create IAM user for bootstrap

Purpose:

- use user for first Terraform apply
- delete user after OIDC path work

Action in AWS console:

- create IAM user
- attach `AdministratorAccess` policy
- create access key
- store access key id and secret access key

## 5. Configure devcontainer credentials

Folder: `repositories/aws-terraform-bootstrap-stack`

File: `.devcontainer/vars.env`

Action:

- set `aws_access_key_id` with IAM user key id
- set `aws_secret_access_key` with IAM user secret
- set `aws_default_region` with region value

In VS Code:

- open folder `repositories/aws-terraform-bootstrap-stack`
- reopen folder in container

In container shell:

- run `aws sts get-caller-identity`

## 6. Run bootstrap stack locally

In container or host:

```bash
cd repositories/aws-terraform-bootstrap-stack
terraform init
terraform plan
terraform apply
```

Result:

- create state bucket
- create lock table
- create modules bucket
- create GitHub OIDC provider and role

## 7. Configure backend and migrate state

File: `repositories/aws-terraform-bootstrap-stack/backend.tf`

Action:

- uncomment `backend "s3"` block
- set bucket name, key, table name, region with real values

Note:

- `key` field define path for state object in bucket

Command:

```bash
terraform init
```

- answer `yes` for state migration question

## 8. Push repositories to GitHub

Create repositories under `PLACEHOLDER_GITHUB_USER_IDENTIFIER` in this order:

1. `reusable-workflows`
2. `aws-terraform-bootstrap-stack`
3. `tfmod-aws-sqs-queue`
4. `aws-my-example-queue`

For each folder in `repositories`:

- init git repository
- set remote to GitHub repository
- commit files
- push to `main` branch

## 9. Run GitHub workflows

1. In `reusable-workflows` no manual step use.
2. In `aws-terraform-bootstrap-stack` run workflow `Terraform Operations` with `plan` and `apply`.
3. In `tfmod-aws-sqs-queue` run workflow `Terraform Module Publisher`.
4. In `aws-my-example-queue` run workflow `Terraform Operations` with `plan` and `apply`.

Workflows:

- use GitHub OIDC provider
- assume IAM role `github-actions-admin-role`
- use S3 backend for state
- read SQS module from modules bucket

## 10. Remove IAM user and secrets

After flows work:

- delete IAM user access key
- delete IAM user
- clean `.devcontainer/vars.env` or host credentials files

From this point:

- use Terraform through GitHub Actions or through OIDC based local configuration
