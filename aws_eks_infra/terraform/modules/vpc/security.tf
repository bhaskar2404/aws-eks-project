# Remove all rules from the default security group so nothing can use it by accident.
resource "aws_default_security_group" "this" {
  vpc_id = aws_vpc.this.id
}

locals {
  security_groups = {
    alb       = "Internal load balancer"
    vpc-link  = "API Gateway VPC link"
    workload  = "EKS worker nodes and pods"
    rds-proxy = "RDS Proxy"
    aurora    = "Aurora PostgreSQL"
    msk       = "MSK brokers"
    jenkins   = "Jenkins deployment agent"
  }

  # Each entry opens one path: source may send to destination on port.
  flows = {
    link_to_alb  = { source = "vpc-link", destination = "alb", port = 443 }
    alb_to_app   = { source = "alb", destination = "workload", port = 8080 }
    app_to_proxy = { source = "workload", destination = "rds-proxy", port = 5432 }
    proxy_to_db  = { source = "rds-proxy", destination = "aurora", port = 5432 }
    app_to_kafka = { source = "workload", destination = "msk", port = 9098 }
  }
}

resource "aws_security_group" "this" {
  for_each    = local.security_groups
  name        = "${var.name}-${each.key}-sg"
  description = each.value
  vpc_id      = aws_vpc.this.id
  tags        = merge(local.tags, { Name = "${var.name}-${each.key}-sg" })
}

resource "aws_vpc_security_group_ingress_rule" "flow" {
  for_each                     = local.flows
  security_group_id            = aws_security_group.this[each.value.destination].id
  referenced_security_group_id = aws_security_group.this[each.value.source].id
  ip_protocol                  = "tcp"
  from_port                    = each.value.port
  to_port                      = each.value.port
  description                  = each.key
}

# The workload and jenkins groups get full egress below, so skip them here.
resource "aws_vpc_security_group_egress_rule" "flow" {
  for_each                     = { for k, v in local.flows : k => v if v.source != "workload" }
  security_group_id            = aws_security_group.this[each.value.source].id
  referenced_security_group_id = aws_security_group.this[each.value.destination].id
  ip_protocol                  = "tcp"
  from_port                    = each.value.port
  to_port                      = each.value.port
  description                  = each.key
}

resource "aws_vpc_security_group_egress_rule" "outbound" {
  for_each          = toset(["workload", "jenkins"])
  security_group_id = aws_security_group.this[each.key].id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1"
  description       = "AWS APIs and package downloads through NAT"
}
