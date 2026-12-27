variable "name" {
  description = "Name prefix, for example orders-dev"
  type        = string
}

variable "vpc_cidr" {
  description = "VPC range. Must be a /16."
  type        = string
  default     = "10.0.0.0/16"
  validation {
    condition     = can(cidrhost(var.vpc_cidr, 0)) && endswith(var.vpc_cidr, "/16")
    error_message = "vpc_cidr must be a valid /16 block."
  }
}

variable "availability_zones" {
  description = "Two or three zone names"
  type        = list(string)
  validation {
    condition     = length(var.availability_zones) >= 2 && length(var.availability_zones) <= 3
    error_message = "Provide 2 or 3 availability zones."
  }
}

variable "single_nat_gateway" {
  description = "true saves money (dev only); false gives one NAT gateway per zone"
  type        = bool
  default     = false
}

variable "flow_log_retention_days" {
  type    = number
  default = 30
}

variable "tags" {
  type    = map(string)
  default = {}
}
