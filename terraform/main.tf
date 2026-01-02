data "aws_caller_identity" "current" {}

module "vpc_sg" {
  source    = "./modules/vpc"
  providers = { aws = aws }

  name     = "sg-vpc"
  cidr     = var.sg_vpc_cidr
  az_count = 2
  tags     = var.tags
}

module "vpc_hk" {
  source    = "./modules/vpc"
  providers = { aws = aws.hk }

  name     = "hk-vpc"
  cidr     = var.hk_vpc_cidr
  az_count = 2
  tags     = var.tags
}

module "tgw_sg" {
  source    = "./modules/tgw"
  providers = { aws = aws }

  name = "tgw-sg"
  vpc_id     = module.vpc_sg.vpc_id
  subnet_ids = module.vpc_sg.public_subnet_ids
}

module "tgw_hk" {
  source    = "./modules/tgw"
  providers = { aws = aws.hk }

  name = "tgw-hk"
  vpc_id     = module.vpc_hk.vpc_id
  subnet_ids = module.vpc_hk.public_subnet_ids
}

# Transit Gateway peering attachment (created in SG and accepted in HK)
resource "aws_ec2_transit_gateway_peering_attachment" "sg_hk" {
  transit_gateway_id   = module.tgw_sg.tgw_id
  peer_transit_gateway_id = module.tgw_hk.tgw_id
  peer_region          = var.aws_region_hk
  peer_account_id      = data.aws_caller_identity.current.account_id

  tags = { Name = "tgw-peering-sg-hk" }
}

resource "aws_ec2_transit_gateway_peering_attachment_accepter" "hk_accept" {
  provider = aws.hk
  transit_gateway_attachment_id = aws_ec2_transit_gateway_peering_attachment.sg_hk.id
}

# VPC peering between SG and HK
resource "aws_vpc_peering_connection" "sg_hk" {
  vpc_id        = module.vpc_sg.vpc_id
  peer_vpc_id   = module.vpc_hk.vpc_id
  peer_region   = var.aws_region_hk
  peer_owner_id = data.aws_caller_identity.current.account_id
  auto_accept   = false
  tags = { Name = "vpc-peering-sg-hk" }
}

resource "aws_vpc_peering_connection_accepter" "hk_accept" {
  provider = aws.hk
  vpc_peering_connection_id = aws_vpc_peering_connection.sg_hk.id
  auto_accept = true
}

# Security services (single-account enablement)
module "security" {
  source    = "./modules/security"
  providers = { aws = aws }
  enable_guardduty = true
  enable_securityhub = true
}
