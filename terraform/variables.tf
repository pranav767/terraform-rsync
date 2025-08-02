variable "aws_region" {
  description = "AWS region"
  type        = string
  default     = "us-west-2"
}

variable "key_name" {
  description = "SSH key pair name"
  type        = string
  default     = "my-terraform-key"
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t2.micro"
}

variable "instance_name" {
  description = "Name tag for the EC2 instance"
  type        = string
  default     = "learn-terraform"
}

variable "security_group_name_prefix" {
  description = "Name prefix for the security group"
  type        = string
  default     = "instance-connect-"
}
