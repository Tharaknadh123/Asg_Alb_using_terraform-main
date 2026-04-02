variable "cidr_block_vpc" {
  type = string
}
variable "vpc_name" {
  type    = string
  default = "Ekart_vpc"
}
variable "public_sn_cidr" {
  type        = list(string)
  description = "List of CIDR blocks for public subnets"
  validation {
    condition     = length(var.public_sn_cidr) == 4
    error_message = "Exactly 4 public subnet CIDRs are required for the architecture."
  }
}
variable webServerDesc{
  type = string
  default = "Allows HTTP from ALB and SSH for webServers"
}
variable "ami_id" {
  type        = string
  description = "AMI ID for EC2 instances (Amazon Linux 2 recommended)"
}

variable "asg_max_instance_size" {
  type        = number
  description = "Maximum number of instances in the ASG"
  validation {
    condition     = var.asg_max_instance_size >= 1 && var.asg_max_instance_size <= 10
    error_message = "ASG max size must be between 1 and 10."
  }
}

variable "asg_min_instance_size" {
  type        = number
  description = "Minimum number of instances in the ASG"
  validation {
    condition     = var.asg_min_instance_size >= 1
    error_message = "ASG min size must be at least 1."
  }
}

variable "asg_desired_instance_size" {
  type        = number
  description = "Desired number of instances in the ASG"
}
variable "asg_name"{
  default = "products_asg"
}
variable "launch_template_name" {
  default = "products_launch_template"
}