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

variable "cpu_target_percent" {
  description = "Average CPU across the web tier that the scaling policy aims for."
  type        = number
  default     = 60
}

variable "certificate_arn" {
  description = "ACM certificate ARN in the same region. Set it to serve HTTPS and redirect port 80 to 443; leave null for plain HTTP."
  type        = string
  default     = null
}
