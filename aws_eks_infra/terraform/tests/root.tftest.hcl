# Plans the whole stack with fake providers: no AWS account, no cost.
mock_provider "aws" {
  mock_data "aws_lb" {
    defaults = { arn = "arn:aws:elasticloadbalancing:us-east-1:111111111111:loadbalancer/app/orders-dev-alb/0123456789abcdef" }
  }
}
mock_provider "random" {}

variables {
  environment          = "dev"
  vpc_cidr             = "10.0.0.0/16"
  availability_zones   = ["us-east-1a", "us-east-1b", "us-east-1c"]
  single_nat_gateway   = true
  node_instance_type   = "t3.large"
  node_min             = 2
  node_max             = 4
  db_instance_class    = "db.t4g.medium"
  kafka_instance_type  = "kafka.t3.small"
  admin_principal_arns = ["arn:aws:iam::111111111111:role/admin"]
}

run "dev_plan" {
  command = plan
}

run "with_domain" {
  command = plan
  variables {
    domain_name    = "api.example.com"
    hosted_zone_id = "Z123456"
  }
}

run "with_api_gateway" {
  command = plan
  variables {
    enable_api_gateway = true
    domain_name        = "api.example.com"
    hosted_zone_id     = "Z123456"
  }
  assert {
    condition     = length(module.api_gateway) == 1
    error_message = "API Gateway was not planned."
  }
}
