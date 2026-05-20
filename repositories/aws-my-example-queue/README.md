# AWS example queue stack

This repository is a Terraform root stack that consumes the SQS queue module published to the S3 modules bucket.

## Version requirements

This stack pins:

- Terraform CLI: `1.15.3`
- AWS provider: `6.44.0`

## Remote state

The stack uses the S3 backend with native lockfile locking:

```hcl
use_lockfile = true
```

It does not use DynamoDB for state locking.

## Workflow behavior

| Trigger | Terraform action |
|---|---|
| `push` | `plan` |
| manual dispatch with `plan` | `plan` |
| manual dispatch with `apply` | `apply` |
| manual dispatch with `destroy` | `destroy` |

Automatic push runs are intentionally limited to `plan`. `apply` and `destroy` remain manual.
