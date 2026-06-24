module "vpc" {
  source = "./modules/vpc"

  name            = "${var.project}-vpc"
  cidr            = var.vpc_cidr
  azs             = var.availability_zones
  public_subnets  = var.public_subnet_cidrs
  private_subnets = var.private_subnet_cidrs

  tags = {
    Project     = var.project
    Environment = var.environment
  }
}

module "alb" {
  source = "./modules/alb"

  name       = "${var.project}-alb"
  vpc_id     = module.vpc.vpc_id
  subnet_ids = module.vpc.public_subnet_ids # las dos subnets publicas

  certificate_arns = var.alb_certificate_arns
  route53_zone_id  = var.route53_zone_id
  route53_records  = var.route53_records

  tags = {
    Project     = var.project
    Environment = var.environment
  }
}

module "ecs" {
  source = "./modules/ecs"

  cluster_name   = var.project
  family         = "${var.project}-webapp"
  container_name = "${var.project}-webapp"
  container_port = var.webapp_container_port

  image  = var.ecs_webapp_image
  cpu    = var.webapp_cpu    # 256 = 0.25 vCPU (minimo Fargate)
  memory = var.webapp_memory # 512 = 0.5 GB RAM
  region = var.region

  # Variables de entorno de la task de la webapp.
  environment = var.webapp_environment

  # Red: VPC + subnets publicas con IP publica.
  vpc_id           = module.vpc.vpc_id
  subnet_ids       = module.vpc.public_subnet_ids
  assign_public_ip = true

  # Enganche al ALB (listener 443) por host header root/www.
  alb_listener_arn      = module.alb.https_listener_arn
  alb_security_group_id = module.alb.security_group_id
  host_headers          = var.webapp_host_headers

  # Autoscaling por uso de CPU.
  autoscaling_min        = var.webapp_autoscaling_min
  autoscaling_max        = var.webapp_autoscaling_max
  autoscaling_cpu_target = var.autoscaling_cpu_target

  listener_rule_priority = 100

  tags = {
    Project     = var.project
    Environment = var.environment
  }
}

module "ecs_api" {
  source = "./modules/ecs"

  # Reutiliza el cluster creado por el modulo "ecs" (webapp).
  create_cluster = false
  cluster_name   = var.project
  cluster_arn    = module.ecs.cluster_id

  family         = "${var.project}-api"
  container_name = "${var.project}-api"
  container_port = var.api_container_port

  image  = var.ecs_api_image
  cpu    = var.api_cpu
  memory = var.api_memory
  region = var.region

  # Variables de entorno de la task de la api.
  environment = var.api_environment

  # Red: VPC + subnets publicas con IP publica.
  vpc_id           = module.vpc.vpc_id
  subnet_ids       = module.vpc.public_subnet_ids
  assign_public_ip = true

  # Enganche al ALB (listener 443) por host header api.
  alb_listener_arn       = module.alb.https_listener_arn
  alb_security_group_id  = module.alb.security_group_id
  host_headers           = var.api_host_headers
  listener_rule_priority = 200

  # Autoscaling por uso de CPU.
  autoscaling_min        = var.api_autoscaling_min
  autoscaling_max        = var.api_autoscaling_max
  autoscaling_cpu_target = var.autoscaling_cpu_target

  tags = {
    Project     = var.project
    Environment = var.environment
  }
}

module "rds" {
  source = "./modules/rds"

  name       = "${var.project}-postgres"
  vpc_id     = module.vpc.vpc_id
  subnet_ids = module.vpc.public_subnet_ids # las dos subnets publicas

  db_name  = var.db_name
  username = var.db_username
  password = var.db_password

  tags = {
    Project     = var.project
    Environment = var.environment
  }
}
