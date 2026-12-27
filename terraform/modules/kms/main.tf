variable "name" { type = string }
variable "region" { type = string }

data "aws_caller_identity" "current" {}

locals {
  root = {
    Sid       = "AccountAdmin"
    Effect    = "Allow"
    Principal = { AWS = "arn:aws:iam::${data.aws_caller_identity.current.account_id}:root" }
    Action    = "kms:*"
    Resource  = "*"
  }
  services = {
    data      = []
    logs      = ["logs.${var.region}.amazonaws.com"]
    messaging = ["sns.amazonaws.com", "cloudwatch.amazonaws.com"]
  }
}

resource "aws_kms_key" "this" {
  for_each                = local.services
  description             = "${var.name} ${each.key}"
  enable_key_rotation     = true
  deletion_window_in_days = 30
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = concat([local.root], [for s in each.value : {
      Sid       = "Service${replace(s, ".", "")}"
      Effect    = "Allow"
      Principal = { Service = s }
      Action    = ["kms:Encrypt*", "kms:Decrypt*", "kms:ReEncrypt*", "kms:GenerateDataKey*", "kms:Describe*"]
      Resource  = "*"
    }])
  })
}

resource "aws_kms_alias" "this" {
  for_each      = local.services
  name          = "alias/${var.name}-${each.key}"
  target_key_id = aws_kms_key.this[each.key].key_id
}

output "key_arns" {
  value = { for k, v in aws_kms_key.this : k => v.arn }
}
