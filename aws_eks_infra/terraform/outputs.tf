# Non-secret values only. The application pipeline reads them from SSM.
locals {
  app_config = merge(
    {
      "cluster-name"   = local.cluster_name
      "ecr-url"        = module.ecr.repository_url
      "db-host"        = module.aurora.proxy_endpoint
      "db-name"        = "orders"
      "db-secret-name" = module.secrets.app_secret_name
      "kafka-brokers"  = module.msk.bootstrap_brokers_iam
      "sns-topic-arn"  = module.sns.topic_arn
      "waf-acl-arn"    = module.alb.waf_acl_arn
      "alb-sg-id"      = module.vpc.security_group_ids["alb"]
      "vpc-id"         = module.vpc.vpc_id
    },
    var.domain_name == "" ? {} : {
      "certificate-arn" = module.alb.certificate_arn
      "host-name"       = var.domain_name
    }
  )
}

resource "aws_ssm_parameter" "app_config" {
  for_each = toset(concat(
    ["cluster-name", "ecr-url", "db-host", "db-name", "db-secret-name", "kafka-brokers", "sns-topic-arn", "waf-acl-arn", "alb-sg-id", "vpc-id"],
    var.domain_name == "" ? [] : ["certificate-arn", "host-name"]
  ))
  name  = "/orders/${var.environment}/${each.key}"
  type  = "String"
  value = local.app_config[each.key]
}

output "cluster_name" { value = local.cluster_name }
output "app_config" { value = local.app_config }
output "db_master_secret_arn" { value = module.aurora.master_secret_arn }
