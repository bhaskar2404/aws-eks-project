# Local-only stack for Floci. Its state is a local file, never the real S3 backend.
terraform {
  required_version = ">= 1.11"
  required_providers {
    aws    = { source = "hashicorp/aws", version = "~> 6.0" }
    random = { source = "hashicorp/random", version = "~> 3.7" }
  }
}

variable "endpoint" {
  type    = string
  default = "http://localhost:4566"
}

provider "aws" {
  region                      = "us-east-1"
  access_key                  = "test"
  secret_key                  = "test"
  skip_credentials_validation = true
  skip_metadata_api_check     = true
  skip_requesting_account_id  = true

  endpoints {
    iam            = var.endpoint
    kms            = var.endpoint
    secretsmanager = var.endpoint
    sns            = var.endpoint
    sqs            = var.endpoint
    sts            = var.endpoint
  }
}

module "kms" {
  source = "../modules/kms"
  name   = "orders-local"
  region = "us-east-1"
}

module "sns" {
  source             = "../modules/sns"
  name               = "orders-local"
  key_arn            = module.kms.key_arns["messaging"]
  notification_email = ""
}

module "secrets" {
  source               = "../modules/secrets-manager"
  name                 = "orders-local"
  key_arn              = module.kms.key_arns["data"]
  recovery_window_days = 0
}

output "sns_topic_arn" { value = module.sns.topic_arn }
output "queue_url" { value = module.sns.queue_url }
output "db_secret_name" { value = module.secrets.app_secret_name }
