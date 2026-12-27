locals {
  name         = "orders-${var.environment}"
  cluster_name = "orders-${var.environment}-eks"
  production   = var.environment == "production"
}

module "vpc" {
  source             = "./modules/vpc"
  name               = local.name
  vpc_cidr           = var.vpc_cidr
  availability_zones = var.availability_zones
  single_nat_gateway = var.single_nat_gateway
}

module "kms" {
  source = "./modules/kms"
  name   = local.name
  region = var.region
}

module "cloudwatch" {
  source            = "./modules/cloudwatch"
  name              = local.name
  cluster_name      = local.cluster_name
  logs_key_arn      = module.kms.key_arns["logs"]
  messaging_key_arn = module.kms.key_arns["messaging"]
  retention_days    = local.production ? 90 : 14
}

module "ecr" {
  source  = "./modules/ecr"
  name    = local.name
  key_arn = module.kms.key_arns["data"]
}

module "secrets" {
  source  = "./modules/secrets-manager"
  name    = local.name
  key_arn = module.kms.key_arns["data"]

  # 0 lets you destroy and recreate dev or staging immediately.
  recovery_window_days = local.production ? 30 : 0
}

module "aurora" {
  source              = "./modules/aurora"
  name                = local.name
  engine_version      = var.aurora_engine_version
  instance_class      = var.db_instance_class
  subnet_ids          = module.vpc.data_subnet_ids
  db_sg_id            = module.vpc.security_group_ids["aurora"]
  proxy_sg_id         = module.vpc.security_group_ids["rds-proxy"]
  key_arn             = module.kms.key_arns["data"]
  app_secret_arn      = module.secrets.app_secret_arn
  deletion_protection = local.production
}

module "msk" {
  source        = "./modules/msk"
  name          = local.name
  kafka_version = var.kafka_version
  instance_type = var.kafka_instance_type
  subnet_ids    = module.vpc.data_subnet_ids
  sg_id         = module.vpc.security_group_ids["msk"]
  key_arn       = module.kms.key_arns["data"]
  logs_key_arn  = module.kms.key_arns["logs"]
}

module "sns" {
  source             = "./modules/sns"
  name               = local.name
  key_arn            = module.kms.key_arns["messaging"]
  notification_email = var.notification_email
}

module "iam" {
  source            = "./modules/iam"
  name              = local.name
  data_key_arn      = module.kms.key_arns["data"]
  messaging_key_arn = module.kms.key_arns["messaging"]
  app_secret_arn    = module.secrets.app_secret_arn
  topic_arn         = module.sns.topic_arn
  msk_cluster_arn   = module.msk.cluster_arn
}

module "eks" {
  source                 = "./modules/eks"
  cluster_name           = local.cluster_name
  kubernetes_version     = var.kubernetes_version
  subnet_ids             = module.vpc.app_subnet_ids
  workload_sg_id         = module.vpc.security_group_ids["workload"]
  jenkins_sg_id          = module.vpc.security_group_ids["jenkins"]
  secrets_key_arn        = module.kms.key_arns["data"]
  cluster_role_arn       = module.iam.cluster_role_arn
  node_role_arn          = module.iam.node_role_arn
  app_role_arn           = module.iam.app_role_arn
  observability_role_arn = module.iam.observability_role_arn
  instance_type          = var.node_instance_type
  node_min               = var.node_min
  node_max               = var.node_max
  admin_principal_arns   = var.admin_principal_arns
  public_access_cidrs    = var.public_access_cidrs

  # Log groups must exist, with retention, before EKS writes to them.
  depends_on = [module.cloudwatch]
}

module "alb" {
  source         = "./modules/alb"
  name           = local.name
  domain_name    = var.domain_name
  hosted_zone_id = var.hosted_zone_id
}

module "api_gateway" {
  source          = "./modules/api-gateway"
  count           = var.enable_api_gateway ? 1 : 0
  name            = local.name
  alb_name        = "${local.name}-alb"
  subnet_ids      = module.vpc.app_subnet_ids
  vpc_link_sg_id  = module.vpc.security_group_ids["vpc-link"]
  domain_name     = var.domain_name
  hosted_zone_id  = var.hosted_zone_id
  certificate_arn = module.alb.certificate_arn
  waf_acl_arn     = module.alb.waf_acl_arn
}
