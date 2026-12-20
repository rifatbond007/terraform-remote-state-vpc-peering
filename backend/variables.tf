variable "region" {
  description = "AWS region for the state bucket and lock table"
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
