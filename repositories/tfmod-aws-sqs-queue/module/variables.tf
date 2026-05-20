variable "queue_name" {
  description = "Name of the SQS queue"
  type        = string
}

variable "tags" {
  description = "Optional tags for the queue"
  type        = map(string)
  default     = {}
}
