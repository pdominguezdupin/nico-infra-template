output "cluster_id" {
  description = "ID/ARN del cluster ECS"
  value       = local.cluster_id
}

output "cluster_name" {
  description = "Nombre del cluster ECS"
  value       = var.cluster_name
}

output "task_definition_arn" {
  description = "ARN de la task definition"
  value       = aws_ecs_task_definition.this.arn
}

output "task_definition_family" {
  description = "Family de la task definition"
  value       = aws_ecs_task_definition.this.family
}

output "execution_role_arn" {
  description = "ARN del rol de ejecucion de la task"
  value       = aws_iam_role.execution.arn
}

output "log_group_name" {
  description = "Nombre del log group de CloudWatch"
  value       = aws_cloudwatch_log_group.this.name
}

output "service_name" {
  description = "Nombre del service ECS"
  value       = aws_ecs_service.this.name
}

output "target_group_arn" {
  description = "ARN del target group de la webapp"
  value       = aws_lb_target_group.this.arn
}

output "service_security_group_id" {
  description = "ID del security group del service"
  value       = aws_security_group.service.id
}
