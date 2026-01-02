variable "enable_guardduty" { type = bool default = true }
variable "enable_securityhub" { type = bool default = true }
variable "enable_securityhub_org" { type = bool default = false }
variable "securityhub_admin_account_id" { type = string default = "" }

variable "enable_aws_config" { type = bool default = false }
variable "config_s3_bucket_name" { type = string default = "" }

resource "aws_guardduty_detector" "this" {
  enable = var.enable_guardduty
}

resource "aws_securityhub_account" "this" {
  depends_on = [aws_guardduty_detector.this]
  count = var.enable_securityhub ? 1 : 0
}

# Optional: designate an organization admin for Security Hub (run from management account)
resource "aws_securityhub_organization_admin_account" "org_admin" {
  count = var.enable_securityhub_org && var.securityhub_admin_account_id != "" ? 1 : 0
  admin_account_id = var.securityhub_admin_account_id
}

# AWS Config recorder and delivery channel (optional - requires `config_s3_bucket_name` to be set)
resource "aws_s3_bucket" "config_bucket" {
  count = var.enable_aws_config && var.config_s3_bucket_name != "" ? 1 : 0
  bucket = var.config_s3_bucket_name
  acl    = "private"
  server_side_encryption_configuration {
    rule {
      apply_server_side_encryption_by_default {
        sse_algorithm = "AES256"
      }
    }
  }
  versioning {
    enabled = true
  }
  tags = { ManagedBy = "terraform" }
}

resource "aws_iam_role" "config_role" {
  count = var.enable_aws_config && var.config_s3_bucket_name != "" ? 1 : 0
  name = "aws_config_role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17",
    Statement = [
      {
        Action = "sts:AssumeRole",
        Effect = "Allow",
        Principal = { Service = "config.amazonaws.com" }
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "config_role_attach" {
  count = var.enable_aws_config && var.config_s3_bucket_name != "" ? 1 : 0
  role = aws_iam_role.config_role[0].name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSConfigRole"
}

resource "aws_config_configuration_recorder" "this" {
  count = var.enable_aws_config && var.config_s3_bucket_name != "" ? 1 : 0
  name = "default"
  role_arn = aws_iam_role.config_role[0].arn
  recording_group {
    all_supported = true
    include_global_resource_types = true
  }
}

resource "aws_config_delivery_channel" "this" {
  count = var.enable_aws_config && var.config_s3_bucket_name != "" ? 1 : 0
  name = "default"
  s3_bucket_name = aws_s3_bucket.config_bucket[0].bucket
}

resource "aws_config_configuration_recorder_status" "this" {
  count = var.enable_aws_config && var.config_s3_bucket_name != "" ? 1 : 0
  name = aws_config_configuration_recorder.this[0].name
  is_enabled = true
}

# Example Config rule guardrails
resource "aws_config_config_rule" "s3_public_read_prohibited" {
  name = "s3-bucket-public-read-prohibited"
  source {
    owner = "AWS"
    source_identifier = "S3_BUCKET_PUBLIC_READ_PROHIBITED"
  }
  count = 1
}

resource "aws_config_config_rule" "restricted_ssh" {
  name = "restricted-ssh"
  source {
    owner = "AWS"
    source_identifier = "INCOMING_SSH_DISABLED"
  }
  count = 1
}
