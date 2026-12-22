output "alb_dns_name" {
  description = "Public DNS name of the load balancer."
  value       = aws_lb.this.dns_name
}

output "autoscaling_group_name" {
  description = "Name of the Auto Scaling group."
  value       = aws_autoscaling_group.this.name
}

output "cpu_scaling_policy_arn" {
  description = "ARN of the CPU target-tracking scaling policy."
  value       = aws_autoscaling_policy.cpu_target.arn
}

output "https_enabled" {
  description = "Whether the ALB serves HTTPS (certificate_arn was set)."
  value       = local.https_enabled
}

output "instance_security_group_id" {
  description = "Security group attached to the instances."
  value       = aws_security_group.instances.id
}
