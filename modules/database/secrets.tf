resource "aws_cloudformation_stack" "database_secret" {
  count = var.deployment_mode == "primary" ? 1 : 0

  name = "${var.regional_name}-database-secret"
  template_body = jsonencode({
    AWSTemplateFormatVersion = "2010-09-09"
    Resources = {
      DatabaseSecret = {
        Type                = "AWS::SecretsManager::Secret"
        DeletionPolicy      = "Retain"
        UpdateReplacePolicy = "Retain"
        Properties = {
          Name        = "${var.regional_name}/database"
          Description = "PostgreSQL credentials for ${var.regional_name}"
          GenerateSecretString = {
            SecretStringTemplate = jsonencode({ username = "appadmin" })
            GenerateStringKey    = "password"
            PasswordLength       = 32
            ExcludePunctuation   = true
          }
        }
      }
    }
    Outputs = {
      SecretArn = {
        Value = { Ref = "DatabaseSecret" }
      }
    }
  })
}

data "aws_secretsmanager_secret_version" "database" {
  count = var.deployment_mode == "primary" ? 1 : 0

  secret_id = aws_cloudformation_stack.database_secret[0].outputs["SecretArn"]
}

