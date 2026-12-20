variable "name" {
  description = "Name prefix for every resource in this VPC"
  type        = string
}

variable "vpc_cidr" {
  description = "CIDR block of the VPC"
  type        = string
}

variable "subnet_cidr" {
  description = "CIDR block of the public subnet"
  type        = string
}

variable "availability_zone" {
  description = "Availability zone of the subnet"
  type        = string
}

variable "internet_cidr" {
  description = "Destination of the default route"
  type        = string
}
