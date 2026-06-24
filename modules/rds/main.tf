# Security group TEMPORAL: permite TODO el trafico entrante y saliente
# desde cualquier origen (0.0.0.0/0). Solo para pruebas, NO usar en prod.
resource "aws_security_group" "allow_all_tmp" {
  name        = "${var.name}-allow-all-tmp"
  description = "TEMPORAL - permite todo el trafico desde cualquier origen"
  vpc_id      = var.vpc_id

  ingress {
    description = "Allow all inbound"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    description = "Allow all outbound"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = merge(var.tags, {
    Name = "${var.name}-allow-all-tmp"
  })
}

module "db" {
  source  = "terraform-aws-modules/rds/aws"
  version = "~> 6.0"

  identifier = var.name

  engine               = "postgres"
  engine_version       = var.engine_version
  family               = "postgres${var.engine_version}"
  major_engine_version = var.engine_version
  instance_class       = var.instance_class

  allocated_storage     = var.allocated_storage
  max_allocated_storage = 0 # desactiva autoscaling de storage (free tier)

  db_name  = var.db_name
  username = var.username
  password = var.password
  port     = 5432

  # No gestionar el password con Secrets Manager, lo pasamos nosotros.
  manage_master_user_password = false

  # Subnet group con las dos subnets publicas + SG allow-all.
  create_db_subnet_group = true
  subnet_ids             = var.subnet_ids
  vpc_security_group_ids = [aws_security_group.allow_all_tmp.id]

  publicly_accessible = true
  multi_az            = false

  # Ajustes free tier / sin costes extra.
  storage_encrypted            = false
  backup_retention_period      = 0
  skip_final_snapshot          = true
  deletion_protection          = false
  monitoring_interval          = 0
  create_monitoring_role       = false
  performance_insights_enabled = false
  create_cloudwatch_log_group  = false

  tags = var.tags
}
