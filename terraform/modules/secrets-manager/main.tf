variable "name" { type = string }
variable "key_arn" { type = string }
variable "recovery_window_days" { type = number }

# Ephemeral + write-only: the password is never saved in Terraform state.
ephemeral "random_password" "app" {
  length  = 32
  special = false
}

resource "aws_secretsmanager_secret" "app" {
  name       = "${var.name}-db-app"
  kms_key_id = var.key_arn

  recovery_window_in_days = var.recovery_window_days
}

resource "aws_secretsmanager_secret_version" "app" {
  secret_id = aws_secretsmanager_secret.app.id
  secret_string_wo = jsonencode({
    username = "orders_app"
    password = ephemeral.random_password.app.result
  })
  secret_string_wo_version = 1
}

output "app_secret_arn" {
  value      = aws_secretsmanager_secret.app.arn
  depends_on = [aws_secretsmanager_secret_version.app]
}
output "app_secret_name" {
  value = aws_secretsmanager_secret.app.name
}
