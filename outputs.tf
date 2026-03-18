# Lab 006-style outputs + Lab 007 requirements

output "vpc_id" {
  description = "ID of the VPC"
  value       = aws_vpc.main.id
}

output "alb_dns_name" {
  description = "DNS name of the Application Load Balancer (same as external ALB)"
  value       = aws_lb.external.dns_name
}

output "external_alb_dns_name" {
  description = "External ALB DNS (Lab 007 wording)"
  value       = aws_lb.external.dns_name
}

output "internal_alb_dns_name" {
  description = "Internal ALB DNS (web tier Nginx proxies /api/* here — bonus)"
  value       = aws_lb.internal.dns_name
}

output "bastion_public_ip" {
  description = "Public IP of the bastion host"
  value       = aws_instance.bastion.public_ip
}

# Lab 006 had a single web EC2; Lab 007 uses ASG behind ALB — use ALB DNS for the app
output "web_tier_note" {
  description = "Web tier is behind ALB (ASG); open alb_dns_name in browser"
  value       = "Use alb_dns_name / external_alb_dns_name — no single web_server_public_ip in Lab 007"
}

output "db_password_ssm_path" {
  description = "SSM path for the database password (Lab 006)"
  value       = aws_ssm_parameter.db_password.name
}

output "ssm_parameter_paths" {
  description = "All SSM parameter paths (Lab 007)"
  value = [
    aws_ssm_parameter.db_password.name,
    aws_ssm_parameter.db_host.name,
  ]
}

# Kept for backward compatibility with your earlier config
output "alb_dns" {
  description = "Alias for alb_dns_name"
  value       = aws_lb.external.dns_name
}
