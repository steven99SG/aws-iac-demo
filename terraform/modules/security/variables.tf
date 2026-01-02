variable "enable_guardduty" { type = bool default = true }
variable "enable_securityhub" { type = bool default = true }

variable "enable_securityhub_org" { type = bool default = false }
variable "securityhub_admin_account_id" { type = string default = "" }

variable "enable_aws_config" { type = bool default = false }
variable "config_s3_bucket_name" { type = string default = "" }
