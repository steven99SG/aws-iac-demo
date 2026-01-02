output "tgw_id" { value = aws_ec2_transit_gateway.this.id }
output "attachment_id" { value = aws_ec2_transit_gateway_vpc_attachment.this.id }
output "route_table_id" { value = aws_ec2_transit_gateway_route_table.this.id }
