output "guardduty_detector_id" { value = aws_guardduty_detector.this.id }
output "securityhub_account_status" { value = aws_securityhub_account.this[0].id }
output "config_bucket" { value = aws_s3_bucket.config_bucket[0].id }
output "config_recorder_name" { value = aws_config_configuration_recorder.this[0].name }
