output "bucket_name" {
  value = module.terraform_modules_bucket.bucket_name
}

output "bucket_arn" {
  value = module.terraform_modules_bucket.bucket_arn
}

output "bucket_region" {
  value = module.terraform_modules_bucket.bucket_region
}

output "versioning_status" {
  value = module.terraform_modules_bucket.versioning_status
}

output "lifecycle_rules_count" {
  value = module.terraform_modules_bucket.lifecycle_rules_count
}
