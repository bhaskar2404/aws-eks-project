# Bucket, key and region come from environments/<env>.backend.hcl
terraform {
  backend "s3" {
    encrypt      = true
    use_lockfile = true # S3-native state locking, no DynamoDB table needed
  }
}
