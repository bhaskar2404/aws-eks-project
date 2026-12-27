variable "name" { type = string }
variable "cluster_name" { type = string }
variable "logs_key_arn" { type = string }
variable "messaging_key_arn" { type = string }
variable "retention_days" { type = number }

locals {
  groups = concat(
    ["/aws/eks/${var.cluster_name}/cluster"],
    [for g in ["application", "dataplane", "host", "performance"] : "/aws/containerinsights/${var.cluster_name}/${g}"]
  )
}

resource "aws_cloudwatch_log_group" "this" {
  for_each          = toset(local.groups)
  name              = each.key
  retention_in_days = var.retention_days
  kms_key_id        = var.logs_key_arn
}

resource "aws_sns_topic" "alarms" {
  name              = "${var.name}-alarms"
  kms_master_key_id = var.messaging_key_arn
}

output "log_group_names" {
  value = [for g in aws_cloudwatch_log_group.this : g.name]
}
output "alarm_topic_arn" {
  value = aws_sns_topic.alarms.arn
}
