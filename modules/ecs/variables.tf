variable "cluster_name" {
  description = "Nombre del cluster ECS"
  type        = string
  default     = "myapp"
}

variable "create_cluster" {
  description = "Si crear el cluster en este modulo (false para reutilizar uno existente)"
  type        = bool
  default     = true
}

variable "cluster_arn" {
  description = "ARN/ID del cluster existente cuando create_cluster = false"
  type        = string
  default     = null
}

variable "environment" {
  description = "Variables de entorno del contenedor (clave => valor)"
  type        = map(string)
  default     = {}
}

variable "family" {
  description = "Nombre (family) de la task definition"
  type        = string
  default     = "myapp-webapp"
}

variable "container_name" {
  description = "Nombre del contenedor"
  type        = string
  default     = "myapp-webapp"
}

variable "container_port" {
  description = "Puerto que expone el contenedor"
  type        = number
  default     = 3000
}

variable "image" {
  description = "Imagen del contenedor (ECR) a desplegar"
  type        = string
}

variable "cpu" {
  description = "CPU de la task en unidades Fargate (256 = 0.25 vCPU, minimo)"
  type        = number
  default     = 256
}

variable "memory" {
  description = "Memoria de la task en MB (512 = 0.5 GB)"
  type        = number
  default     = 512
}

variable "region" {
  description = "Region AWS (para los logs de CloudWatch)"
  type        = string
}

variable "vpc_id" {
  description = "ID de la VPC donde corre el service"
  type        = string
}

variable "subnet_ids" {
  description = "Subnets (publicas) donde se colocan las tasks"
  type        = list(string)
}

variable "assign_public_ip" {
  description = "Asignar IP publica a las tasks"
  type        = bool
  default     = true
}

variable "alb_listener_arn" {
  description = "ARN del listener HTTPS (443) del ALB al que enganchar la regla"
  type        = string
}

variable "alb_security_group_id" {
  description = "ID del security group del ALB (origen permitido hacia el service)"
  type        = string
}

variable "host_headers" {
  description = "Host headers que enrutan al service (root y www)"
  type        = list(string)
}

variable "listener_rule_priority" {
  description = "Prioridad de la regla en el listener 443"
  type        = number
  default     = 100
}

variable "health_check_path" {
  description = "Path para el health check del target group"
  type        = string
  default     = "/"
}

variable "desired_count" {
  description = "Numero deseado de tasks al arrancar"
  type        = number
  default     = 1
}

variable "autoscaling_min" {
  description = "Minimo de tasks para autoscaling"
  type        = number
  default     = 1
}

variable "autoscaling_max" {
  description = "Maximo de tasks para autoscaling"
  type        = number
  default     = 3
}

variable "autoscaling_cpu_target" {
  description = "Umbral (%) de CPU para escalar"
  type        = number
  default     = 75
}

variable "tags" {
  description = "Tags adicionales para los recursos ECS"
  type        = map(string)
  default     = {}
}
