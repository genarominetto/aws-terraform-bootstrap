data "aws_region" "current" {}

resource "aws_s3_bucket" "this" {
  bucket = var.bucket_name

  # NOTE: lifecycle meta-arguments must be static. Variables are not allowed here.
  lifecycle {
    prevent_destroy = true
  }
}
