provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      project_url = var.project_url
    }
  }
}
