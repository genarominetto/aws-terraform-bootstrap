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

The GitHub workflow publishes the contents of `module/` to the S3 modules bucket through the reusable module publishing workflow.

| Event | Published paths |
|---|---|
| branch push | `latest`, date-based path |
| Git tag push | `latest`, date-based path, Git tag path |
| manual dispatch | `latest`, date-based path |

The `stable` path is not published.

Example tag flow:

```bash
git tag v1.0.0
git push origin v1.0.0
```

That tag push publishes a module path based on `v1.0.0`.
