output "public_alb_dns_name" {
  description = "Public web entry point."
  value       = aws_lb.public.dns_name
}

output "internal_alb_dns_name" {
  description = "Private application load balancer DNS name."
  value       = aws_lb.internal.dns_name
}

output "artifact_bucket_name" {
  description = "Private S3 bucket for application build artifacts."
  value       = aws_s3_bucket.artifacts.bucket
}

output "database_endpoint" {
  description = "RDS endpoint for the application tier."
  value       = aws_db_instance.main.endpoint
  sensitive   = true
}

output "web_autoscaling_group_name" {
  description = "Name of the web tier Auto Scaling Group."
  value       = aws_autoscaling_group.web.name
}

output "app_autoscaling_group_name" {
  description = "Name of the application tier Auto Scaling Group."
  value       = aws_autoscaling_group.app.name
}

output "web_target_cpu_utilization" {
  description = "Configured web tier target CPU utilization percentage."
  value       = var.web_target_cpu_utilization
}

output "app_target_cpu_utilization" {
  description = "Configured application tier target CPU utilization percentage."
  value       = var.app_target_cpu_utilization
}

