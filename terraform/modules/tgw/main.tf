variable "name" { type = string }
variable "vpc_id" { type = string }
variable "subnet_ids" { type = list(string) }

resource "aws_ec2_transit_gateway" "this" {
  description = var.name
  default_route_table_association = "enable"
  default_route_table_propagation = "enable"
  tags = { Name = var.name }
}

resource "aws_ec2_transit_gateway_vpc_attachment" "this" {
  transit_gateway_id = aws_ec2_transit_gateway.this.id
  vpc_id             = var.vpc_id
  subnet_ids         = var.subnet_ids
  tags = { Name = "${var.name}-attachment" }
}

resource "aws_ec2_transit_gateway_route_table" "this" {
  transit_gateway_id = aws_ec2_transit_gateway.this.id
  tags = { Name = "${var.name}-rt" }
}

resource "aws_ec2_transit_gateway_route_table_association" "attachment_assoc" {
  transit_gateway_route_table_id = aws_ec2_transit_gateway_route_table.this.id
  transit_gateway_attachment_id = aws_ec2_transit_gateway_vpc_attachment.this.id
}

resource "aws_ec2_transit_gateway_route_table_propagation" "attachment_prop" {
  transit_gateway_route_table_id = aws_ec2_transit_gateway_route_table.this.id
  transit_gateway_attachment_id = aws_ec2_transit_gateway_vpc_attachment.this.id
}

output "tgw_id" { value = aws_ec2_transit_gateway.this.id }
output "attachment_id" { value = aws_ec2_transit_gateway_vpc_attachment.this.id }
output "route_table_id" { value = aws_ec2_transit_gateway_route_table.this.id }
