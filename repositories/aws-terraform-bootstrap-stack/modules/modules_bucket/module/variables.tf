variable "bucket_name" {
  description = "The name of the centralized Terraform module artifacts bucket."
  type        = string
}

variable "versioning_enabled" {
  description = "Whether to enable versioning on the artifacts bucket."
  type        = bool
  default     = true
}

variable "expiration_days" {
  description = "Number of days before objects are expired from the bucket."
  type        = number
  default     = 1095
}
