resource "aws_kms_key" "backup_primary" {
  count = var.deployment_mode == "primary" ? 1 : 0

  description             = "Primary backup vault for ${var.regional_name}"
  deletion_window_in_days = 30
  enable_key_rotation     = true
}

resource "aws_kms_key" "backup_recovery" {
  provider = aws.recovery
  count    = var.deployment_mode == "primary" ? 1 : 0

  description             = "Recovery backup vault for ${var.project_name}"
  deletion_window_in_days = 30
  enable_key_rotation     = true
}

resource "aws_backup_vault" "primary" {
  count = var.deployment_mode == "primary" ? 1 : 0

  name        = "${var.regional_name}-backup"
  kms_key_arn = aws_kms_key.backup_primary[0].arn
}

resource "aws_backup_vault" "recovery" {
  provider = aws.recovery
  count    = var.deployment_mode == "primary" ? 1 : 0

  name        = "${var.project_name}-${var.recovery_region}-recovery"
  kms_key_arn = aws_kms_key.backup_recovery[0].arn
}

data "aws_iam_policy_document" "backup_assume_role" {
  statement {
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["backup.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "backup" {
  count = var.deployment_mode == "primary" ? 1 : 0

  name               = "${var.regional_name}-backup"
  assume_role_policy = data.aws_iam_policy_document.backup_assume_role.json
}

resource "aws_iam_role_policy_attachment" "backup" {
  count = var.deployment_mode == "primary" ? 1 : 0

  role       = aws_iam_role.backup[0].name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSBackupServiceRolePolicyForBackup"
}

resource "aws_iam_role_policy_attachment" "restore" {
  count = var.deployment_mode == "primary" ? 1 : 0

  role       = aws_iam_role.backup[0].name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSBackupServiceRolePolicyForRestores"
}

data "aws_iam_policy_document" "backup_keys" {
  count = var.deployment_mode == "primary" ? 1 : 0

  statement {
    actions = [
      "kms:Decrypt",
      "kms:DescribeKey",
      "kms:Encrypt",
      "kms:GenerateDataKey*",
      "kms:ReEncrypt*",
    ]
    resources = [
      var.database_kms_key_arn,
      aws_kms_key.backup_primary[0].arn,
      aws_kms_key.backup_recovery[0].arn,
    ]
  }

  statement {
    actions = ["kms:CreateGrant"]
    resources = [
      var.database_kms_key_arn,
      aws_kms_key.backup_primary[0].arn,
      aws_kms_key.backup_recovery[0].arn,
    ]

    condition {
      test     = "Bool"
      variable = "kms:GrantIsForAWSResource"
      values   = ["true"]
    }
  }
}

resource "aws_iam_role_policy" "backup_keys" {
  count = var.deployment_mode == "primary" ? 1 : 0

  role   = aws_iam_role.backup[0].id
  policy = data.aws_iam_policy_document.backup_keys[0].json
}

resource "aws_backup_plan" "database" {
  count = var.deployment_mode == "primary" ? 1 : 0

  name = "${var.regional_name}-daily"

  rule {
    rule_name         = "daily-database"
    target_vault_name = aws_backup_vault.primary[0].name
    schedule          = "cron(0 20 * * ? *)"
    start_window      = 60
    completion_window = 180

    lifecycle {
      delete_after = 14
    }

    copy_action {
      destination_vault_arn = aws_backup_vault.recovery[0].arn

      lifecycle {
        delete_after = 30
      }
    }
  }
}

resource "aws_backup_selection" "database" {
  count = var.deployment_mode == "primary" ? 1 : 0

  name         = "${var.regional_name}-database"
  iam_role_arn = aws_iam_role.backup[0].arn
  plan_id      = aws_backup_plan.database[0].id
  resources    = [var.database_arn]

  depends_on = [
    aws_iam_role_policy_attachment.backup,
    aws_iam_role_policy_attachment.restore,
    aws_iam_role_policy.backup_keys,
  ]
}
