output "alb_dns_name" {
  description = "Open this in a browser after apply (https:// when certificate_arn is set)."
  value       = module.web.alb_dns_name
}

output "autoscaling_group_name" {
  description = "Auto Scaling group of the web tier."
  value       = module.web.autoscaling_group_name
}

output "cpu_scaling_policy_arn" {
  description = "CPU target-tracking policy attached to the Auto Scaling group."
  value       = module.web.cpu_scaling_policy_arn
}

output "flow_log_group_name" {
  description = "CloudWatch Logs group with the VPC flow logs."
  value       = module.vpc.flow_log_group_name
}

output "vpc_id" {
  description = "VPC ID."
  value       = module.vpc.vpc_id
}
