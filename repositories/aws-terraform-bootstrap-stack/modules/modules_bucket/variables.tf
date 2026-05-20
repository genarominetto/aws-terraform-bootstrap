variable "modules_bucket_name" {
  description = "S3 bucket name for Terraform modules"
  type        = string
}

variable "modules_bucket_versioning_enabled" {
  description = "Flag for versioning on modules bucket"
  type        = bool
  default     = true
}

variable "modules_bucket_expiration_days" {
  description = "Days before module objects expire"
  type        = number
  default     = 1095
}
