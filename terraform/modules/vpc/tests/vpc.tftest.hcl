# Runs with a fake AWS provider: no account, no cost.
mock_provider "aws" {
  mock_resource "aws_cloudwatch_log_group" {
    defaults = { arn = "arn:aws:logs:us-east-1:111111111111:log-group:test" }
  }
  mock_resource "aws_iam_role" {
    defaults = { arn = "arn:aws:iam::111111111111:role/test" }
  }
}

variables {
  name               = "orders-test"
  availability_zones = ["us-east-1a", "us-east-1b", "us-east-1c"]
}

run "three_zones" {
  assert {
    condition     = length(aws_nat_gateway.this) == 3
    error_message = "Expected one NAT gateway per zone."
  }
  assert {
    condition     = aws_subnet.app["us-east-1a"].cidr_block == "10.0.16.0/20"
    error_message = "Unexpected app subnet range."
  }
  assert {
    condition     = aws_subnet.data["us-east-1c"].cidr_block == "10.0.66.0/24"
    error_message = "Unexpected data subnet range."
  }
}

run "single_nat" {
  variables {
    single_nat_gateway = true
  }
  assert {
    condition     = length(aws_nat_gateway.this) == 1
    error_message = "Expected exactly one NAT gateway."
  }
}
