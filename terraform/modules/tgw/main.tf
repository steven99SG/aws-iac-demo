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

output "tgw_id" { value = aws_ec2_transit_gateway.this.id }
output "attachment_id" { value = aws_ec2_transit_gateway_vpc_attachment.this.id }
