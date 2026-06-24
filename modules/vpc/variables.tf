variable "name" {
  description = "Nombre de la VPC"
  type        = string
}

variable "cidr" {
  description = "Rango CIDR principal de la VPC"
  type        = string
}

variable "azs" {
  description = "Zonas de disponibilidad donde crear las subnets"
  type        = list(string)
}

variable "public_subnets" {
  description = "Lista de CIDRs para las subnets publicas"
  type        = list(string)
}

variable "private_subnets" {
  description = "Lista de CIDRs para las subnets privadas"
  type        = list(string)
}

variable "tags" {
  description = "Tags adicionales para los recursos de la VPC"
  type        = map(string)
  default     = {}
}
