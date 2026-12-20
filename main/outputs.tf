output "ec2_a_public_ip" {
  value = aws_instance.a.public_ip
}

output "ec2_a_private_ip" {
  value = aws_instance.a.private_ip
}

output "ec2_b_public_ip" {
  value = aws_instance.b.public_ip
}

output "ec2_b_private_ip" {
  value = aws_instance.b.private_ip
}

output "peering_connection_id" {
  value = aws_vpc_peering_connection.a_to_b.id
}

output "peering_status" {
  value = aws_vpc_peering_connection.a_to_b.accept_status
}

output "route_table_ids" {
  value = {
    vpc_a = module.vpc_a.route_table_id
    vpc_b = module.vpc_b.route_table_id
  }
}
