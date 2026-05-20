variable "tf_state_bucket_name" {
  description = "S3 bucket name for Terraform state"
  type        = string
}

variable "tf_lock_table_name" {
  description = "DynamoDB table name for Terraform locks"
  type        = string
}

variable "noncurrent_version_expiration_days" {
  description = "Days before noncurrent versions expire"
  type        = number
  default     = 90
}
