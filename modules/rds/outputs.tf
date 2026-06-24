output "db_instance_id" {
  description = "ID de la instancia RDS"
  value       = module.db.db_instance_identifier
}

output "db_endpoint" {
  description = "Endpoint de conexion (host:puerto)"
  value       = module.db.db_instance_endpoint
}

output "db_address" {
  description = "Hostname de la instancia RDS"
  value       = module.db.db_instance_address
}

output "db_port" {
  description = "Puerto de la base de datos"
  value       = module.db.db_instance_port
}

output "db_name" {
  description = "Nombre de la base de datos inicial"
  value       = module.db.db_instance_name
}

output "security_group_id" {
  description = "ID del security group allow-all temporal"
  value       = aws_security_group.allow_all_tmp.id
}
