output "vpc_id" {
  description = "ID de la VPC"
  value       = module.vpc.vpc_id
}

output "vpc_cidr_block" {
  description = "CIDR block de la VPC"
  value       = module.vpc.vpc_cidr_block
}

output "public_subnet_ids" {
  description = "IDs de las subnets publicas"
  value       = module.vpc.public_subnet_ids
}

output "private_subnet_ids" {
  description = "IDs de las subnets privadas"
  value       = module.vpc.private_subnet_ids
}

output "alb_dns_name" {
  description = "DNS name publico del ALB"
  value       = module.alb.alb_dns_name
}

output "alb_route53_records" {
  description = "FQDNs apuntados al ALB via Route53"
  value       = module.alb.route53_record_fqdns
}

output "ecs_cluster_name" {
  description = "Nombre del cluster ECS"
  value       = module.ecs.cluster_name
}

output "ecs_task_definition_arn" {
  description = "ARN de la task definition de la webapp"
  value       = module.ecs.task_definition_arn
}

output "ecs_service_name" {
  description = "Nombre del service ECS de la webapp"
  value       = module.ecs.service_name
}

output "ecs_target_group_arn" {
  description = "ARN del target group de la webapp"
  value       = module.ecs.target_group_arn
}

output "ecs_api_service_name" {
  description = "Nombre del service ECS de la api"
  value       = module.ecs_api.service_name
}

output "ecs_api_target_group_arn" {
  description = "ARN del target group de la api"
  value       = module.ecs_api.target_group_arn
}

output "rds_endpoint" {
  description = "Endpoint de conexion de la base de datos PostgreSQL"
  value       = module.rds.db_endpoint
}

output "rds_address" {
  description = "Hostname de la instancia RDS"
  value       = module.rds.db_address
}

output "rds_security_group_id" {
  description = "ID del security group de RDS"
  value       = module.rds.security_group_id
}
