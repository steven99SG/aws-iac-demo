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

# Direct Connect placeholder (uncomment and set variables when ready)
# Note: provide `dx_gateway_id` and `dx_gateway_owner_account_id` in `terraform.tfvars` and set
# `enable_dx = true` to create these association resources. Review AWS docs before applying.
#
# resource "aws_dx_gateway_association" "sg_to_dx" {
#   count = var.enable_dx ? 1 : 0
#   dx_gateway_id = var.dx_gateway_id
#   associated_gateway_id = module.tgw_sg.tgw_id
#   associated_gateway_owner_account_id = var.dx_gateway_owner_account_id
#   associated_gateway_type = "transitGateway"
# }
#
# resource "aws_dx_gateway_association" "hk_to_dx" {
#   count = var.enable_dx ? 1 : 0
#   provider = aws.hk
#   dx_gateway_id = var.dx_gateway_id
#   associated_gateway_id = module.tgw_hk.tgw_id
#   associated_gateway_owner_account_id = var.dx_gateway_owner_account_id
#   associated_gateway_type = "transitGateway"
# }

# Routes from VPC route tables to their regional TGWs to reach the remote VPC CIDRs
resource "aws_route" "sg_to_hk_via_tgw" {
  route_table_id = module.vpc_sg.public_route_table_id
  destination_cidr_block = var.hk_vpc_cidr
  transit_gateway_id = module.tgw_sg.tgw_id
}

resource "aws_route" "hk_to_sg_via_tgw" {
  provider = aws.hk
  route_table_id = module.vpc_hk.public_route_table_id
  destination_cidr_block = var.sg_vpc_cidr
  transit_gateway_id = module.tgw_hk.tgw_id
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

# TGW routes to forward traffic to the peering attachment
resource "aws_ec2_transit_gateway_route" "sg_to_hk" {
  transit_gateway_route_table_id = module.tgw_sg.route_table_id
  destination_cidr_block = module.vpc_hk.vpc_cidr
  transit_gateway_attachment_id = aws_ec2_transit_gateway_peering_attachment.sg_hk.id
}

resource "aws_ec2_transit_gateway_route" "hk_to_sg" {
  provider = aws.hk
  transit_gateway_route_table_id = module.tgw_hk.route_table_id
  destination_cidr_block = module.vpc_sg.vpc_cidr
  transit_gateway_attachment_id = aws_ec2_transit_gateway_peering_attachment.sg_hk.id
}

# Propagate the peering attachment into each TGW route table so propagated routes are visible
resource "aws_ec2_transit_gateway_route_table_propagation" "sg_peer_propagation" {
  transit_gateway_attachment_id = aws_ec2_transit_gateway_peering_attachment.sg_hk.id
  transit_gateway_route_table_id = module.tgw_sg.route_table_id
}

resource "aws_ec2_transit_gateway_route_table_propagation" "hk_peer_propagation" {
  provider = aws.hk
  transit_gateway_attachment_id = aws_ec2_transit_gateway_peering_attachment.sg_hk.id
  transit_gateway_route_table_id = module.tgw_hk.route_table_id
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

# Routes for VPC peering (SG <-> HK)
resource "aws_route" "sg_to_hk_peering" {
  route_table_id = module.vpc_sg.public_route_table_id
  destination_cidr_block = module.vpc_hk.vpc_cidr
  vpc_peering_connection_id = aws_vpc_peering_connection.sg_hk.id
}

resource "aws_route" "hk_to_sg_peering" {
  provider = aws.hk
  route_table_id = module.vpc_hk.public_route_table_id
  destination_cidr_block = module.vpc_sg.vpc_cidr
  vpc_peering_connection_id = aws_vpc_peering_connection.sg_hk.id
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

  enable_aws_config = var.enable_aws_config
  config_s3_bucket_name = var.config_s3_bucket_name
  enable_securityhub_org = var.enable_securityhub_org
  securityhub_admin_account_id = var.securityhub_admin_account_id
}
