variable "aws_region" {
  type    = string
  default = "PLACEHOLDER_AWS_REGION"
}

variable "environment" {
  type    = string
  default = "prod"
}

variable "project_url" {
  type = string
}

variable "queue_name" {
  type    = string
  default = "my-example-queue"
}
