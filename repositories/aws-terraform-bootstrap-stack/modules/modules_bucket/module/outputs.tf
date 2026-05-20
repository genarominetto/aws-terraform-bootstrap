output "bucket_name" {
  description = "Name of the Terraform modules artifacts bucket."
  value       = aws_s3_bucket.this.bucket
}

output "bucket_arn" {
  description = "ARN of the Terraform modules artifacts bucket."
  value       = aws_s3_bucket.this.arn
}

output "bucket_region" {
  description = "AWS region in which the bucket is created."
  value       = data.aws_region.current.region
}

output "versioning_status" {
  description = "Current status of bucket versioning."
  value       = aws_s3_bucket_versioning.this.versioning_configuration[0].status
}

output "lifecycle_rules_count" {
  description = "Number of lifecycle rules applied to the bucket."
  value       = length(aws_s3_bucket_lifecycle_configuration.this.rule)
}
