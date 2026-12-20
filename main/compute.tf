data "aws_ssm_parameter" "al2023" {
  name = var.ami_ssm_parameter
}

resource "aws_key_pair" "lab" {
  key_name   = "${var.project}-key"
  public_key = file(pathexpand(var.public_key_path))
}

resource "aws_instance" "a" {
  ami                    = data.aws_ssm_parameter.al2023.insecure_value
  instance_type          = var.instance_type
  subnet_id              = module.vpc_a.subnet_id
  vpc_security_group_ids = [aws_security_group.a.id]
  key_name               = aws_key_pair.lab.key_name

  # Size and type are left at the AMI default (8 GiB, gp3).
  root_block_device {
    tags = merge(local.common_tags, { Name = "${var.project}-ec2-a-root" })
  }

  tags = { Name = "${var.project}-ec2-a" }

  # A newly published AMI must not replace a running instance.
  lifecycle {
    ignore_changes = [ami]
  }
}

resource "aws_instance" "b" {
  ami                    = data.aws_ssm_parameter.al2023.insecure_value
  instance_type          = var.instance_type
  subnet_id              = module.vpc_b.subnet_id
  vpc_security_group_ids = [aws_security_group.b.id]
  key_name               = aws_key_pair.lab.key_name

  root_block_device {
    tags = merge(local.common_tags, { Name = "${var.project}-ec2-b-root" })
  }

  tags = { Name = "${var.project}-ec2-b" }

  lifecycle {
    ignore_changes = [ami]
  }
}
