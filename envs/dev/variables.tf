variable "region" {
  description = "AWS region."
  type        = string
  default     = "ap-south-1"
}

variable "project" {
  description = "Project name used as a prefix."
  type        = string
  default     = "foundation"
}

variable "environment" {
  description = "Environment name."
  type        = string
  default     = "dev"
}

variable "instance_type" {
  description = "EC2 instance type for the web tier."
  type        = string
  default     = "t3.micro"
}
