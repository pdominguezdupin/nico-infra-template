variable "name" {
  description = "Nombre/identificador base para los recursos RDS"
  type        = string
}

variable "vpc_id" {
  description = "ID de la VPC donde se crea el security group"
  type        = string
}

variable "subnet_ids" {
  description = "Subnets que componen el DB subnet group (las dos publicas)"
  type        = list(string)
}

variable "db_name" {
  description = "Nombre de la base de datos inicial"
  type        = string
  default     = "myapp"
}

variable "username" {
  description = "Usuario master de la base de datos"
  type        = string
  default     = "myapp_admin"
}

variable "password" {
  description = "Password del usuario master"
  type        = string
  sensitive   = true
}

variable "instance_class" {
  description = "Clase de instancia (db.t3.micro entra en free tier)"
  type        = string
  default     = "db.t3.micro"
}

variable "engine_version" {
  description = "Version mayor de PostgreSQL"
  type        = string
  default     = "16"
}

variable "allocated_storage" {
  description = "Almacenamiento en GB (free tier hasta 20)"
  type        = number
  default     = 20
}

variable "tags" {
  description = "Tags adicionales para los recursos RDS"
  type        = map(string)
  default     = {}
}
