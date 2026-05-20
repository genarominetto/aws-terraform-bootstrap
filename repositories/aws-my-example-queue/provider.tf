provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      Environment = var.environment
      project_url = var.project_url
    }
  }
}
