###############################################################################
# General
###############################################################################

variable "region" {
  description = "AWS region donde se despliega la infraestructura"
  type        = string
  default     = "us-east-1"
}

variable "project" {
  description = "Nombre del proyecto, usado para nombrar y etiquetar recursos"
  type        = string
  default     = "myapp"
}

variable "environment" {
  description = "Entorno de despliegue (dev, staging, prod)"
  type        = string
  default     = "dev"
}

###############################################################################
# Red (VPC)
###############################################################################

variable "vpc_cidr" {
  description = "Rango CIDR principal de la VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "public_subnet_cidrs" {
  description = "Lista de CIDRs para las subnets publicas"
  type        = list(string)
  default     = ["10.0.0.0/24", "10.0.1.0/24"]
}

variable "private_subnet_cidrs" {
  description = "Lista de CIDRs para las subnets privadas"
  type        = list(string)
  default     = ["10.0.10.0/24", "10.0.11.0/24"]
}

variable "availability_zones" {
  description = "Zonas de disponibilidad para distribuir las subnets"
  type        = list(string)
  default     = ["us-east-1a", "us-east-1b"]
}

###############################################################################
# Base de datos (RDS PostgreSQL)
###############################################################################

variable "db_name" {
  description = "Nombre de la base de datos PostgreSQL inicial"
  type        = string
  default     = "myapp"
}

variable "db_username" {
  description = "Usuario master de la base de datos"
  type        = string
  default     = "myapp_admin"
}

variable "db_password" {
  description = "Password del usuario master. No poner valores reales aqui: usar TF_VAR_db_password o un tfvars no versionado"
  type        = string
  sensitive   = true
}

###############################################################################
# ECS - Webapp
###############################################################################

variable "ecs_webapp_image" {
  description = "Imagen de contenedor (ECR) a desplegar en la task de la webapp"
  type        = string
}

variable "webapp_container_port" {
  description = "Puerto que expone el contenedor de la webapp"
  type        = number
  default     = 3000
}

variable "webapp_cpu" {
  description = "CPU de la task webapp en unidades Fargate (256 = 0.25 vCPU)"
  type        = number
  default     = 256
}

variable "webapp_memory" {
  description = "Memoria de la task webapp en MB (512 = 0.5 GB)"
  type        = number
  default     = 512
}

variable "webapp_environment" {
  description = "Variables de entorno de la task de la webapp (clave => valor)"
  type        = map(string)
  default     = {}
}

variable "webapp_host_headers" {
  description = "Host headers (FQDN) que enrutan al service de la webapp en el ALB"
  type        = list(string)
}

variable "webapp_autoscaling_min" {
  description = "Minimo de tasks para autoscaling de la webapp"
  type        = number
  default     = 1
}

variable "webapp_autoscaling_max" {
  description = "Maximo de tasks para autoscaling de la webapp"
  type        = number
  default     = 3
}

###############################################################################
# ECS - API
###############################################################################

variable "ecs_api_image" {
  description = "Imagen de contenedor (ECR) a desplegar en la task de la api"
  type        = string
}

variable "api_container_port" {
  description = "Puerto que expone el contenedor de la api (debe coincidir con PORT del entorno)"
  type        = number
  default     = 3098
}

variable "api_cpu" {
  description = "CPU de la task api en unidades Fargate (256 = 0.25 vCPU)"
  type        = number
  default     = 256
}

variable "api_memory" {
  description = "Memoria de la task api en MB (512 = 0.5 GB)"
  type        = number
  default     = 512
}

variable "api_environment" {
  description = "Variables de entorno de la task de la api (clave => valor)"
  type        = map(string)
  default     = {}
}

variable "api_host_headers" {
  description = "Host headers (FQDN) que enrutan al service de la api en el ALB"
  type        = list(string)
}

variable "api_autoscaling_min" {
  description = "Minimo de tasks para autoscaling de la api"
  type        = number
  default     = 1
}

variable "api_autoscaling_max" {
  description = "Maximo de tasks para autoscaling de la api"
  type        = number
  default     = 3
}

variable "autoscaling_cpu_target" {
  description = "Umbral (%) de CPU para escalar los services ECS"
  type        = number
  default     = 75
}

###############################################################################
# ALB / DNS
###############################################################################

variable "alb_certificate_arns" {
  description = "ARNs de certificados ACM a adjuntar al listener 443 (el primero es el default)"
  type        = list(string)
}

variable "route53_zone_id" {
  description = "Hosted zone ID de Route53 para los registros alias del ALB"
  type        = string
}

variable "route53_records" {
  description = "FQDNs a apuntar con alias hacia el ALB"
  type        = list(string)
  default     = []
}
