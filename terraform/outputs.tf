output "vpc_sg_id" { value = module.vpc_sg.vpc_id }
output "vpc_hk_id" { value = module.vpc_hk.vpc_id }
output "tgw_sg_id" { value = module.tgw_sg.tgw_id }
output "tgw_hk_id" { value = module.tgw_hk.tgw_id }
output "vpc_peering_id" { value = aws_vpc_peering_connection.sg_hk.id }
output "tgw_peering_id" { value = aws_ec2_transit_gateway_peering_attachment.sg_hk.id }
