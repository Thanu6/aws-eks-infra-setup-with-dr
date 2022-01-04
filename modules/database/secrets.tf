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

resource "aws_security_group" "database_rotation" {
  count = var.deployment_mode == "primary" ? 1 : 0

  name        = "${var.regional_name}-database-rotation"
  description = "Outbound access for database credential rotation"
  vpc_id      = var.vpc_id

  egress {
    from_port   = 5432
    to_port     = 5432
    protocol    = "tcp"
    cidr_blocks = [var.vpc_cidr]
  }

  egress {
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_cloudformation_stack" "database_secret_attachment" {
  count = var.deployment_mode == "primary" ? 1 : 0

  name = "${var.regional_name}-database-secret-attachment"
  template_body = jsonencode({
    AWSTemplateFormatVersion = "2010-09-09"
    Resources = {
      DatabaseSecretAttachment = {
        Type = "AWS::SecretsManager::SecretTargetAttachment"
        Properties = {
          SecretId   = aws_cloudformation_stack.database_secret[0].outputs["SecretArn"]
          TargetId   = aws_db_instance.main[0].id
          TargetType = "AWS::RDS::DBInstance"
        }
      }
    }
    Outputs = {
      SecretArn = {
        Value = { Ref = "DatabaseSecretAttachment" }
      }
    }
  })
}

resource "aws_cloudformation_stack" "database_secret_rotation" {
  count = var.deployment_mode == "primary" ? 1 : 0

  name         = "${var.regional_name}-database-secret-rotation"
  capabilities = ["CAPABILITY_IAM", "CAPABILITY_AUTO_EXPAND"]

  template_body = jsonencode({
    AWSTemplateFormatVersion = "2010-09-09"
    Transform                = "AWS::SecretsManager-2020-07-23"
    Resources = {
      DatabaseSecretRotation = {
        Type = "AWS::SecretsManager::RotationSchedule"
        Properties = {
          SecretId = aws_cloudformation_stack.database_secret_attachment[0].outputs["SecretArn"]
          HostedRotationLambda = {
            RotationType        = "PostgreSQLSingleUser"
            RotationLambdaName  = "${var.regional_name}-database-rotation"
            VpcSecurityGroupIds = aws_security_group.database_rotation[0].id
            VpcSubnetIds        = join(",", var.private_subnet_ids)
          }
          RotationRules = {
            AutomaticallyAfterDays = 90
          }
        }
      }
    }
  })

}
