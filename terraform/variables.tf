variable "aws_profile" {
  type    = string
  default = ""
  description = "Optional AWS CLI profile name to use with providers"
}

variable "aws_region_sg" {
  description = "Singapore region"
  type        = string
  default     = "ap-southeast-1"
}

variable "aws_region_hk" {
  description = "Hong Kong region"
  type        = string
  default     = "ap-east-1"
}

variable "sg_vpc_cidr" {
  type    = string
  default = "10.0.0.0/16"
}

variable "hk_vpc_cidr" {
  type    = string
  default = "10.100.0.0/16"
}

variable "tags" {
  type = map(string)
  default = { "ManagedBy" = "terraform" }
}

# Security module variables
variable "enable_aws_config" {
  type    = bool
  default = false
}

variable "config_s3_bucket_name" {
  type    = string
  default = ""
  description = "S3 bucket name for AWS Config delivery. Required if enable_aws_config=true."
}

variable "enable_securityhub_org" {
  type    = bool
  default = false
  description = "Set to true to configure an organization admin for Security Hub (run from management account)."
}

variable "securityhub_admin_account_id" {
  type    = string
  default = ""
  description = "Account ID of the Security Hub admin (management) account, if using org-wide Security Hub."
}

variable "enable_dx" {
  type        = bool
  default     = false
  description = "Set to true to enable Direct Connect association placeholders"
}

variable "dx_gateway_id" {
  type        = string
  default     = ""
  description = "Direct Connect Gateway ID (set before enabling DX association)"
}

variable "dx_gateway_owner_account_id" {
  type        = string
  default     = ""
  description = "Owner account ID for the Direct Connect Gateway (if different)"
} 
