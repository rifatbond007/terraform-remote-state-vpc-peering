resource "aws_security_group" "a" {
  name        = "${var.project}-sg-a"
  description = "SSH from my IP, ICMP from VPC-B"
  vpc_id      = module.vpc_a.vpc_id

  tags = { Name = "${var.project}-sg-a" }
}

resource "aws_vpc_security_group_ingress_rule" "a_ssh" {
  security_group_id = aws_security_group.a.id
  description       = "SSH from my IP"
  ip_protocol       = "tcp"
  from_port         = 22
  to_port           = 22
  cidr_ipv4         = "${var.my_ip}/32"
}

resource "aws_vpc_security_group_ingress_rule" "a_icmp" {
  security_group_id = aws_security_group.a.id
  description       = "ICMP from VPC-B"
  ip_protocol       = "icmp"
  from_port         = -1
  to_port           = -1
  cidr_ipv4         = var.vpc_b_cidr
}

resource "aws_vpc_security_group_egress_rule" "a_all" {
  security_group_id = aws_security_group.a.id
  description       = "All outbound"
  ip_protocol       = "-1"
  cidr_ipv4         = var.internet_cidr
}

resource "aws_security_group" "b" {
  name        = "${var.project}-sg-b"
  description = "SSH from my IP, ICMP from VPC-A"
  vpc_id      = module.vpc_b.vpc_id

  tags = { Name = "${var.project}-sg-b" }
}

resource "aws_vpc_security_group_ingress_rule" "b_ssh" {
  security_group_id = aws_security_group.b.id
  description       = "SSH from my IP"
  ip_protocol       = "tcp"
  from_port         = 22
  to_port           = 22
  cidr_ipv4         = "${var.my_ip}/32"
}

resource "aws_vpc_security_group_ingress_rule" "b_icmp" {
  security_group_id = aws_security_group.b.id
  description       = "ICMP from VPC-A"
  ip_protocol       = "icmp"
  from_port         = -1
  to_port           = -1
  cidr_ipv4         = var.vpc_a_cidr
}

resource "aws_vpc_security_group_egress_rule" "b_all" {
  security_group_id = aws_security_group.b.id
  description       = "All outbound"
  ip_protocol       = "-1"
  cidr_ipv4         = var.internet_cidr
}
