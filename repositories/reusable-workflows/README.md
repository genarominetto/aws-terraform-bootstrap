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
- publish the module directory to the S3 modules bucket

Publishing behavior:

| Event from caller | Published paths |
|---|---|
| branch push | `latest`, date-based path |
| Git tag push | `latest`, date-based path, Git tag path |
| manual dispatch | `latest`, date-based path |

The `stable` publishing path is intentionally removed.
