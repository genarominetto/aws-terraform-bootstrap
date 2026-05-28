# tfmod-aws-sqs-queue

This repository contains a simple Terraform module for creating an SQS queue.

The module source lives in:

```text
module/
```

## Version requirements

The module pins:

- Terraform CLI: `1.15.3`
- AWS provider: `6.44.0`

## Publishing behavior

The GitHub workflow packages the contents of `module/` as a ZIP archive through the reusable module publishing workflow. Each published version is uploaded to the S3 modules bucket as a single ZIP object, and Terraform consumers reference that archive directly.

| Event | Published ZIP artifacts |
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

The `stable` path is not published.

Example tag flow:

```bash
git tag v1.0.0
git push origin v1.0.0
```

That tag push publishes the `tfmod-aws-sqs-queue/v1.0.0.zip` module artifact.
