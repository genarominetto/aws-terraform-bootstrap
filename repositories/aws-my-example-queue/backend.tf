terraform {
  backend "s3" {
    bucket       = "PLACEHOLDER_S3_BACKEND_BUCKET"
    key          = "queues/my_example_queue/terraform.tfstate"
    region       = "PLACEHOLDER_AWS_REGION"
    use_lockfile = true
    encrypt      = true
  }
}
