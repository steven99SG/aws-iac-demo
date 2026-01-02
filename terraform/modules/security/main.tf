variable "enable_guardduty" { type = bool default = true }
variable "enable_securityhub" { type = bool default = true }

resource "aws_guardduty_detector" "this" {
  enable = var.enable_guardduty
}

resource "aws_securityhub_account" "this" {
  depends_on = [aws_guardduty_detector.this]
}

# Example Config rule guardrails
resource "aws_config_config_rule" "s3_public_read_prohibited" {
  name = "s3-bucket-public-read-prohibited"
  source {
    owner = "AWS"
    source_identifier = "S3_BUCKET_PUBLIC_READ_PROHIBITED"
  }
}

resource "aws_config_config_rule" "restricted_ssh" {
  name = "restricted-ssh"
  source {
    owner = "AWS"
    source_identifier = "INCOMING_SSH_DISABLED"
  }
}
