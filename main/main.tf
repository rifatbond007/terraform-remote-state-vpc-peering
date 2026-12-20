locals {
  common_tags = {
    Project   = var.project
    Env       = var.env
    ManagedBy = "terraform"
  }
}

# Only use a zone that actually offers the chosen instance type.
data "aws_ec2_instance_type_offerings" "available" {
  location_type = "availability-zone"

  filter {
    name   = "instance-type"
    values = [var.instance_type]
  }
}

locals {
  availability_zone = sort(data.aws_ec2_instance_type_offerings.available.locations)[0]
}

module "vpc_a" {
  source = "./modules/vpc"

  name              = "${var.project}-vpc-a"
  vpc_cidr          = var.vpc_a_cidr
  subnet_cidr       = var.subnet_a_cidr
  availability_zone = local.availability_zone
  internet_cidr     = var.internet_cidr
}

module "vpc_b" {
  source = "./modules/vpc"

  name              = "${var.project}-vpc-b"
  vpc_cidr          = var.vpc_b_cidr
  subnet_cidr       = var.subnet_b_cidr
  availability_zone = local.availability_zone
  internet_cidr     = var.internet_cidr
}
