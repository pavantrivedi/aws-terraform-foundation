variable "name" {
  description = "Name prefix for all resources."
  type        = string
}

variable "vpc_id" {
  description = "VPC to deploy into."
  type        = string
}

variable "public_subnet_ids" {
  description = "Subnets for the load balancer."
  type        = list(string)
}

variable "private_subnet_ids" {
  description = "Subnets for the instances."
  type        = list(string)
}

variable "instance_type" {
  description = "EC2 instance type."
  type        = string
  default     = "t3.micro"
}

variable "min_size" {
  description = "Minimum number of instances."
  type        = number
  default     = 2
}

variable "max_size" {
  description = "Maximum number of instances."
  type        = number
  default     = 4
}

variable "desired_capacity" {
  description = "Number of instances at creation. After that the CPU scaling policy sets it, and Terraform leaves it alone."
  type        = number
  default     = 2
}

variable "cpu_target_percent" {
  description = "Average CPU utilisation across the group that target tracking aims for."
  type        = number
  default     = 60

  validation {
    condition     = var.cpu_target_percent > 0 && var.cpu_target_percent < 100
    error_message = "cpu_target_percent must be between 0 and 100."
  }
}

variable "instance_warmup_seconds" {
  description = "Seconds a new instance needs before its metrics count towards scaling and instance refresh."
  type        = number
  default     = 120
}

variable "certificate_arn" {
  description = "ACM certificate for the HTTPS listener. When set, the ALB serves HTTPS on 443 and port 80 redirects to it. When null, the ALB serves plain HTTP on 80."
  type        = string
  default     = null
}

variable "ssl_policy" {
  description = "TLS policy for the HTTPS listener. The default allows TLS 1.3 and 1.2 with forward-secret AEAD ciphers only."
  type        = string
  default     = "ELBSecurityPolicy-TLS13-1-2-Res-2021-06"
}

variable "allowed_ingress_cidrs" {
  description = "CIDRs allowed to reach the ALB on port 80 (and 443 when HTTPS is on). Restrict this outside of demos."
  type        = list(string)
  default     = ["0.0.0.0/0"]
}

variable "enable_deletion_protection" {
  description = "Protect the ALB from accidental deletion."
  type        = bool
  default     = false
}

variable "tags" {
  description = "Tags applied to every resource."
  type        = map(string)
  default     = {}
}
