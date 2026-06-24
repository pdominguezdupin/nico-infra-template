variable "name" {
  description = "Nombre del Application Load Balancer"
  type        = string
}

variable "vpc_id" {
  description = "ID de la VPC donde se crea el security group del ALB"
  type        = string
}

variable "subnet_ids" {
  description = "Subnets publicas donde se expone el ALB"
  type        = list(string)
}

variable "certificate_arns" {
  description = "ARNs de certificados ACM. El primero es el cert por defecto del listener 443, el resto se adjuntan via SNI"
  type        = list(string)
}

variable "route53_zone_id" {
  description = "Hosted zone ID de Route53 donde crear los registros alias"
  type        = string
}

variable "route53_records" {
  description = "Nombres de dominio (FQDN) a apuntar con alias A hacia el ALB"
  type        = list(string)
  default     = []
}

variable "tags" {
  description = "Tags adicionales para los recursos del ALB"
  type        = map(string)
  default     = {}
}
