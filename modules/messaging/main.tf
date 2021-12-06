data "aws_caller_identity" "current" {}

data "aws_partition" "current" {}

data "aws_iam_policy_document" "messaging_key" {
  statement {
    sid       = "AccountAdministration"
    actions   = ["kms:*"]
    resources = ["*"]

    principals {
      type        = "AWS"
      identifiers = ["arn:${data.aws_partition.current.partition}:iam::${data.aws_caller_identity.current.account_id}:root"]
    }
  }

  statement {
    sid       = "SnsDeliveryToEncryptedQueue"
    actions   = ["kms:Decrypt", "kms:GenerateDataKey*"]
    resources = ["*"]

    principals {
      type        = "Service"
      identifiers = ["sns.amazonaws.com"]
    }
  }
}

resource "aws_kms_key" "messaging" {
  description             = "SNS and SQS encryption for ${var.regional_name}"
  deletion_window_in_days = 30
  enable_key_rotation     = true
  policy                  = data.aws_iam_policy_document.messaging_key.json
}

resource "aws_sns_topic" "events" {
  name              = "${var.regional_name}-events"
  kms_master_key_id = aws_kms_key.messaging.arn
}

resource "aws_sqs_queue" "dead_letter" {
  name                      = "${var.regional_name}-dead-letter"
  kms_master_key_id         = aws_kms_key.messaging.arn
  message_retention_seconds = 1209600
}

