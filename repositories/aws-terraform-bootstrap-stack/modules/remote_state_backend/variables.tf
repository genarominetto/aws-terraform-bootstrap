variable "tf_state_bucket_name" {
  description = "S3 bucket name for Terraform state"
  type        = string
}

variable "noncurrent_version_expiration_days" {
  description = "Days before noncurrent versions expire"
  type        = number
  default     = 90
}
