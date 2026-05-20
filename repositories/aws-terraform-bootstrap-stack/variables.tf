variable "project_url" {
  description = "URL of the project or repository related to this stack"
  type        = string
  default     = "https://example.com/"
}

variable "aws_region" {
  description = "AWS region to deploy resources"
  type        = string
  default     = "PLACEHOLDER_AWS_REGION"
}

variable "environment" {
  description = "Deployment environment"
  type        = string
  default     = "prod"
}