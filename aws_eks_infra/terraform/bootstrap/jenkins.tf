# IAM role for the Jenkins agent EC2 instance. No access keys are stored in Jenkins.
resource "aws_iam_role" "jenkins_terraform" {
  name = "jenkins-terraform-agent"
  assume_role_policy = jsonencode({
    Version   = "2012-10-17"
    Statement = [{ Effect = "Allow", Principal = { Service = "ec2.amazonaws.com" }, Action = "sts:AssumeRole" }]
  })
}

resource "aws_iam_role_policy_attachment" "jenkins_power_user" {
  role       = aws_iam_role.jenkins_terraform.name
  policy_arn = "arn:aws:iam::aws:policy/PowerUserAccess"
}

# PowerUserAccess excludes IAM, so allow only what the modules need, on orders-* names.
resource "aws_iam_role_policy" "jenkins_iam" {
  name = "manage-orders-roles"
  role = aws_iam_role.jenkins_terraform.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "iam:CreateRole", "iam:DeleteRole", "iam:GetRole", "iam:UpdateRole", "iam:UpdateAssumeRolePolicy",
          "iam:TagRole", "iam:UntagRole", "iam:PassRole", "iam:PutRolePolicy", "iam:GetRolePolicy",
          "iam:DeleteRolePolicy", "iam:AttachRolePolicy", "iam:DetachRolePolicy",
          "iam:ListRolePolicies", "iam:ListAttachedRolePolicies", "iam:ListInstanceProfilesForRole"
        ]
        Resource = "arn:aws:iam::${data.aws_caller_identity.current.account_id}:role/orders-*"
      },
      {
        Effect   = "Allow"
        Action   = ["iam:CreateServiceLinkedRole", "iam:GetRole"]
        Resource = "arn:aws:iam::${data.aws_caller_identity.current.account_id}:role/aws-service-role/*"
      }
    ]
  })
}

resource "aws_iam_instance_profile" "jenkins_terraform" {
  name = "jenkins-terraform-agent"
  role = aws_iam_role.jenkins_terraform.name
}

output "jenkins_instance_profile" {
  value = aws_iam_instance_profile.jenkins_terraform.name
}
