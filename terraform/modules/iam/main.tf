variable "name" { type = string }
variable "data_key_arn" { type = string }
variable "messaging_key_arn" { type = string }
variable "app_secret_arn" { type = string }
variable "topic_arn" { type = string }
variable "msk_cluster_arn" { type = string }

locals {
  trust = {
    cluster       = { Service = "eks.amazonaws.com", Actions = ["sts:AssumeRole"] }
    node          = { Service = "ec2.amazonaws.com", Actions = ["sts:AssumeRole"] }
    app           = { Service = "pods.eks.amazonaws.com", Actions = ["sts:AssumeRole", "sts:TagSession"] }
    observability = { Service = "pods.eks.amazonaws.com", Actions = ["sts:AssumeRole", "sts:TagSession"] }
  }
  managed = {
    cluster  = { role = "cluster", arn = "AmazonEKSClusterPolicy" }
    worker   = { role = "node", arn = "AmazonEKSWorkerNodePolicy" }
    cni      = { role = "node", arn = "AmazonEKS_CNI_Policy" }
    ecr      = { role = "node", arn = "AmazonEC2ContainerRegistryReadOnly" }
    cw_agent = { role = "observability", arn = "CloudWatchAgentServerPolicy" }
    xray     = { role = "observability", arn = "AWSXrayWriteOnlyAccess" }
  }
  topic_prefix = "${replace(var.msk_cluster_arn, ":cluster/", ":topic/")}/order-created*"
  group_prefix = "${replace(var.msk_cluster_arn, ":cluster/", ":group/")}/orders-*"
}

resource "aws_iam_role" "this" {
  for_each = local.trust
  name     = "${var.name}-${each.key}"
  assume_role_policy = jsonencode({
    Version   = "2012-10-17"
    Statement = [{ Effect = "Allow", Principal = { Service = each.value.Service }, Action = each.value.Actions }]
  })
}

resource "aws_iam_role_policy_attachment" "this" {
  for_each   = local.managed
  role       = aws_iam_role.this[each.value.role].name
  policy_arn = "arn:aws:iam::aws:policy/${each.value.arn}"
}

resource "aws_iam_role_policy" "cluster_kms" {
  name = "encrypt-kubernetes-secrets"
  role = aws_iam_role.this["cluster"].id
  policy = jsonencode({
    Version   = "2012-10-17"
    Statement = [{ Effect = "Allow", Action = ["kms:Encrypt", "kms:Decrypt", "kms:DescribeKey", "kms:CreateGrant"], Resource = var.data_key_arn }]
  })
}

resource "aws_iam_role_policy" "app" {
  name = "orders-app"
  role = aws_iam_role.this["app"].id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      { Effect = "Allow", Action = ["kafka-cluster:Connect", "kafka-cluster:WriteDataIdempotently"], Resource = var.msk_cluster_arn },
      { Effect = "Allow", Action = ["kafka-cluster:CreateTopic", "kafka-cluster:DescribeTopic", "kafka-cluster:ReadData", "kafka-cluster:WriteData"], Resource = local.topic_prefix },
      { Effect = "Allow", Action = ["kafka-cluster:DescribeGroup", "kafka-cluster:AlterGroup"], Resource = local.group_prefix },
      { Effect = "Allow", Action = "sns:Publish", Resource = var.topic_arn },
      { Effect = "Allow", Action = ["kms:GenerateDataKey*", "kms:Decrypt"], Resource = var.messaging_key_arn },
      { Effect = "Allow", Action = ["secretsmanager:GetSecretValue", "secretsmanager:DescribeSecret"], Resource = var.app_secret_arn },
      { Effect = "Allow", Action = "kms:Decrypt", Resource = var.data_key_arn }
    ]
  })
}

output "cluster_role_arn" {
  value      = aws_iam_role.this["cluster"].arn
  depends_on = [aws_iam_role_policy_attachment.this, aws_iam_role_policy.cluster_kms]
}
output "node_role_arn" {
  value      = aws_iam_role.this["node"].arn
  depends_on = [aws_iam_role_policy_attachment.this]
}
output "app_role_arn" {
  value      = aws_iam_role.this["app"].arn
  depends_on = [aws_iam_role_policy.app]
}
output "observability_role_arn" {
  value      = aws_iam_role.this["observability"].arn
  depends_on = [aws_iam_role_policy_attachment.this]
}
