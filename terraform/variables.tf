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
