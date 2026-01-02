provider "aws" {
  region  = var.aws_region_sg
  profile = var.aws_profile
}

provider "aws" {
  alias   = "hk"
  region  = var.aws_region_hk
  profile = var.aws_profile
}
