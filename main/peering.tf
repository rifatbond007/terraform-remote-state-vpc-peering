# Same account and region, so the request can be accepted automatically.
resource "aws_vpc_peering_connection" "a_to_b" {
  vpc_id      = module.vpc_a.vpc_id
  peer_vpc_id = module.vpc_b.vpc_id
  auto_accept = true

  tags = { Name = "${var.project}-a-to-b" }
}

# Peering needs a route on each side: one for requests, one for replies.
resource "aws_route" "a_to_b" {
  count = var.enable_route_a_to_b ? 1 : 0

  route_table_id            = module.vpc_a.route_table_id
  destination_cidr_block    = module.vpc_b.vpc_cidr
  vpc_peering_connection_id = aws_vpc_peering_connection.a_to_b.id
}

resource "aws_route" "b_to_a" {
  count = var.enable_route_b_to_a ? 1 : 0

  route_table_id            = module.vpc_b.route_table_id
  destination_cidr_block    = module.vpc_a.vpc_cidr
  vpc_peering_connection_id = aws_vpc_peering_connection.a_to_b.id
}
