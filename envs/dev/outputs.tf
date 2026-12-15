output "alb_dns_name" {
  description = "Open this in a browser after apply."
  value       = module.web.alb_dns_name
}

output "vpc_id" {
  description = "VPC ID."
  value       = module.vpc.vpc_id
}
