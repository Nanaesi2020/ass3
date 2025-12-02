# Outputs

output "vpc_id" {
  description = "VPC ID"
  value       = aws_vpc.main.id
}

output "public_subnet_ids" {
  description = "Public subnet IDs"
  value       = aws_subnet.public[*].id
}

output "private_subnet_ids" {
  description = "Private subnet IDs"
  value       = aws_subnet.private[*].id
}

output "alb_dns_name" {
  description = "DNS name of the Application Load Balancer"
  value       = aws_lb.main.dns_name
}

output "alb_url" {
  description = "URL of the Application Load Balancer"
  value       = "http://${aws_lb.main.dns_name}"
}

output "alb_arn" {
  description = "ARN of the Application Load Balancer"
  value       = aws_lb.main.arn
}

output "target_group_arn" {
  description = "ARN of the target group"
  value       = aws_lb_target_group.app.arn
}

output "ecs_cluster_name" {
  description = "Name of the ECS cluster"
  value       = aws_ecs_cluster.main.name
}

output "ecs_cluster_arn" {
  description = "ARN of the ECS cluster"
  value       = aws_ecs_cluster.main.arn
}

output "ecs_service_name" {
  description = "Name of the ECS service"
  value       = aws_ecs_service.app.name
}

output "ecs_task_definition_arn" {
  description = "ARN of the ECS task definition"
  value       = aws_ecs_task_definition.app.arn
}

output "cloudwatch_log_group" {
  description = "CloudWatch log group for ECS"
  value       = aws_cloudwatch_log_group.ecs.name
}

output "codepipeline_name" {
  description = "Name of the CodePipeline"
  value       = aws_codepipeline.app.name
}

output "codepipeline_url" {
  description = "URL to view the CodePipeline"
  value       = "https://${var.aws_region}.console.aws.amazon.com/codesuite/codepipeline/pipelines/${aws_codepipeline.app.name}/view"
}

output "codebuild_project_name" {
  description = "Name of the CodeBuild project"
  value       = aws_codebuild_project.app.name
}

output "github_connection_arn" {
  description = "ARN of the GitHub connection (needs manual activation)"
  value       = aws_codestarconnections_connection.github.arn
}

output "github_connection_status" {
  description = "Status of the GitHub connection"
  value       = aws_codestarconnections_connection.github.connection_status
}

output "s3_bucket_name" {
  description = "Name of the S3 bucket for CodePipeline artifacts"
  value       = aws_s3_bucket.codepipeline_bucket.id
}

output "sns_topic_arn" {
  description = "ARN of the SNS topic for pipeline approvals"
  value       = aws_sns_topic.pipeline_approvals.arn
}

output "nat_gateway_ip" {
  description = "Elastic IP of the NAT Gateway"
  value       = aws_eip.nat.public_ip
}

output "ecr_repository_url" {
  description = "ECR repository URL (manually created)"
  value       = "${var.aws_account_id}.dkr.ecr.${var.aws_region}.amazonaws.com/${var.ecr_repository_name}"
}

# Security Groups
output "alb_security_group_id" {
  description = "Security group ID for ALB"
  value       = aws_security_group.alb.id
}

output "ecs_security_group_id" {
  description = "Security group ID for ECS tasks"
  value       = aws_security_group.ecs_tasks.id
}

# IAM Roles
output "ecs_task_execution_role_arn" {
  description = "ARN of ECS task execution role"
  value       = aws_iam_role.ecs_task_execution_role.arn
}

output "ecs_task_role_arn" {
  description = "ARN of ECS task role"
  value       = aws_iam_role.ecs_task_role.arn
}

# Important Notes
output "important_notes" {
  description = "Important setup notes"
  value = <<-EOT
    
    ========================================
    IMPORTANT NEXT STEPS:
    ========================================
    
    1. ACTIVATE GITHUB CONNECTION:
       - Go to: https://${var.aws_region}.console.aws.amazon.com/codesuite/settings/connections
       - Find: ${var.project_name}-github-connection
       - Click "Update pending connection" and authorize with GitHub
    
    2. CONFIRM SNS EMAIL SUBSCRIPTION:
       - Check your email for SNS subscription confirmation
       - Click the confirmation link to receive pipeline approval notifications
    
    3. PUSH INITIAL IMAGE TO ECR:
       - ECR repo already exists: ${var.ecr_repository_name}
       - Build and push your Docker image:
         docker build -t ${var.ecr_repository_name} .
         aws ecr get-login-password --region ${var.aws_region} | docker login --username AWS --password-stdin ${var.aws_account_id}.dkr.ecr.${var.aws_region}.amazonaws.com
         docker tag ${var.ecr_repository_name}:latest ${var.aws_account_id}.dkr.ecr.${var.aws_region}.amazonaws.com/${var.ecr_repository_name}:latest
         docker push ${var.aws_account_id}.dkr.ecr.${var.aws_region}.amazonaws.com/${var.ecr_repository_name}:latest
    
    4. ACCESS YOUR APPLICATION:
       - URL: http://${aws_lb.main.dns_name}
       - Wait 3-5 minutes after deployment for health checks to pass
    
    5. TRIGGER PIPELINE:
       - Push a change to GitHub repository: ${var.github_repo}
       - Pipeline will pause at Approval stage
       - Go to CodePipeline console and manually approve
    
    6. VIEW RESOURCES:
       - CodePipeline: https://${var.aws_region}.console.aws.amazon.com/codesuite/codepipeline/pipelines/${aws_codepipeline.app.name}/view
       - ECS Cluster: https://${var.aws_region}.console.aws.amazon.com/ecs/home?region=${var.aws_region}#/clusters/${aws_ecs_cluster.main.name}
       - CloudWatch Logs: https://${var.aws_region}.console.aws.amazon.com/cloudwatch/home?region=${var.aws_region}#logsV2:log-groups/log-group/${replace(aws_cloudwatch_log_group.ecs.name, "/", "$252F")}
    
    ========================================
  EOT
}
