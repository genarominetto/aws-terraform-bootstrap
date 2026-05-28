# Reusable workflows

This repository contains the shared GitHub Actions workflows used by the student Terraform repositories.

## Terraform operations workflow

File:

```text
.github/workflows/terraform-operations.yml
```

Purpose:

- install Terraform CLI `1.15.3`
- assume the AWS role through GitHub OIDC
- run Terraform against the calling repository

Supported actions:

| Action | Behavior |
|---|---|
| `plan` | Runs `terraform init`, `terraform plan`, and displays the saved plan |
| `apply` | Runs `terraform init`, creates a saved plan, displays it, then applies that plan |
| `destroy` | Runs `terraform init`, then `terraform destroy` |

The input `terraform_action` defaults to `plan`, which allows caller workflows triggered by `push` to run without requiring manual dispatch inputs.

## Terraform module publishing workflow

File:

```text
.github/workflows/terraform-module-publish.yml
```

Purpose:

- install Terraform CLI `1.15.3`
- validate the module under `module/`
- package the module under `module/` as a ZIP archive
- upload each version as a single S3 object to the S3 modules bucket
- let Terraform consumers read the ZIP artifact directly through the `s3::https://.../*.zip` module source syntax

Publishing behavior:

| Event from caller | Published ZIP artifacts |
|---|---|
| branch push | `latest.zip`, `YYYY-MM-DD.zip` |
| Git tag push | `latest.zip`, `YYYY-MM-DD.zip`, `v1.0.0.zip` |
| manual dispatch | `latest.zip`, `YYYY-MM-DD.zip` |

Example S3 object keys:

```text
tfmod-aws-sqs-queue/latest.zip
tfmod-aws-sqs-queue/2026-05-28.zip
tfmod-aws-sqs-queue/v1.0.0.zip
```

The workflow verifies publication with `head-object` against each ZIP object. The `stable` publishing path is intentionally removed.
