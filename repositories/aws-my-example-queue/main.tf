module "queue" {
  # Correct S3 source path format for Terraform
  source = "s3::https://PLACEHOLDER_S3_MODULES_BUCKET.s3.PLACEHOLDER_AWS_REGION.amazonaws.com/tfmod-aws-sqs-queue/latest.zip"

  queue_name = var.queue_name

  tags = {
    Environment = var.environment
  }
}
