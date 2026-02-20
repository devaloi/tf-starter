output "role_arn" {
  description = "IAM role ARN"
  value       = aws_iam_role.this.arn
}

output "role_name" {
  description = "IAM role name"
  value       = aws_iam_role.this.name
}

output "instance_profile_arn" {
  description = "Instance profile ARN (empty if not created)"
  value       = var.create_instance_profile ? aws_iam_instance_profile.this[0].arn : ""
}

output "ecs_s3_access_policy_json" {
  description = "IAM policy JSON for ECS S3 access"
  value       = data.aws_iam_policy_document.ecs_s3_access.json
}

output "ecs_rds_connect_policy_json" {
  description = "IAM policy JSON for ECS RDS connect"
  value       = data.aws_iam_policy_document.ecs_rds_connect.json
}

output "cloudwatch_logs_policy_json" {
  description = "IAM policy JSON for CloudWatch Logs"
  value       = data.aws_iam_policy_document.cloudwatch_logs.json
}
