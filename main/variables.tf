variable "region" {
  description = "AWS region"
  type        = string
  default     = "ap-southeast-1"
}

variable "project" {
  description = "Project name, used in resource names and the Project tag"
  type        = string
  default     = "vpc-peering-lab"
}

variable "env" {
  description = "Environment name, used in the Env tag"
  type        = string
  default     = "dev"
}

variable "vpc_a_cidr" {
  description = "CIDR block of VPC-A (must not overlap VPC-B)"
  type        = string
  default     = "10.0.0.0/16"
}

variable "subnet_a_cidr" {
  description = "CIDR block of the VPC-A subnet"
  type        = string
  default     = "10.0.1.0/24"
}

variable "vpc_b_cidr" {
  description = "CIDR block of VPC-B (must not overlap VPC-A)"
  type        = string
  default     = "10.1.0.0/16"
}

variable "subnet_b_cidr" {
  description = "CIDR block of the VPC-B subnet"
  type        = string
  default     = "10.1.1.0/24"
}

variable "internet_cidr" {
  description = "Any IPv4 address: used for default routes and outbound traffic, never for SSH"
  type        = string
  default     = "0.0.0.0/0"
}

variable "my_ip" {
  description = "Your public IPv4 address without a mask (curl -4 https://checkip.amazonaws.com). SSH is allowed only from my_ip/32"
  type        = string

  validation {
    condition     = can(cidrnetmask("${var.my_ip}/32")) && var.my_ip != "0.0.0.0"
    error_message = "my_ip must be a single IPv4 address without a mask, for example 203.0.113.10."
  }
}

variable "instance_type" {
  description = "EC2 instance type (free-tier eligible only)"
  type        = string
  default     = "t2.micro"

  # t2.micro is the only type this account lists as free-tier eligible:
  # aws ec2 describe-instance-types --filters Name=free-tier-eligible,Values=true
  validation {
    condition     = contains(["t2.micro"], var.instance_type)
    error_message = "Use a free-tier-eligible instance type. In this account that is t2.micro only."
  }
}

variable "ami_ssm_parameter" {
  description = "SSM public parameter that holds the latest Amazon Linux 2023 AMI ID"
  type        = string
  default     = "/aws/service/ami-amazon-linux-latest/al2023-ami-kernel-default-x86_64"
}

variable "public_key_path" {
  description = "Path to the SSH public key installed on both instances"
  type        = string
  default     = "~/.ssh/id_ed25519.pub"
}

variable "enable_route_a_to_b" {
  description = "Create the VPC-A route to VPC-B. Set to false for the route-removal test"
  type        = bool
  default     = true
}

variable "enable_route_b_to_a" {
  description = "Create the VPC-B route to VPC-A. Set to false for the route-removal test"
  type        = bool
  default     = true
}
