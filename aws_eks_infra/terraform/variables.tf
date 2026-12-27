variable "region" {
  type    = string
  default = "us-east-1"
}

variable "environment" {
  type = string
  validation {
    condition     = contains(["dev", "staging", "production"], var.environment)
    error_message = "environment must be dev, staging or production."
  }
}

variable "vpc_cidr" { type = string }
variable "availability_zones" { type = list(string) }
variable "single_nat_gateway" { type = bool }

variable "kubernetes_version" {
  type    = string
  default = "1.36"
}
variable "node_instance_type" { type = string }
variable "node_min" { type = number }
variable "node_max" { type = number }

variable "admin_principal_arns" {
  description = "IAM role ARNs that get cluster admin"
  type        = list(string)
  validation {
    condition     = length(var.admin_principal_arns) > 0
    error_message = "Set at least one admin role ARN, or nobody can use the cluster."
  }
}
variable "public_access_cidrs" {
  description = "Leave empty for a private-only EKS API"
  type        = list(string)
  default     = []
}

variable "aurora_engine_version" {
  type    = string
  default = "17.9"
}
variable "db_instance_class" { type = string }

variable "kafka_version" {
  type    = string
  default = "3.9.x"
}
variable "kafka_instance_type" { type = string }

variable "notification_email" {
  type    = string
  default = ""
}
variable "domain_name" {
  description = "API host name. Empty skips the certificate."
  type        = string
  default     = ""
}
variable "hosted_zone_id" {
  type    = string
  default = ""
}

variable "enable_api_gateway" {
  description = "Set true after the application's first deployment has created the internal ALB"
  type        = bool
  default     = false
  validation {
    condition     = !var.enable_api_gateway || (var.domain_name != "" && var.hosted_zone_id != "")
    error_message = "API Gateway needs domain_name and hosted_zone_id."
  }
}
