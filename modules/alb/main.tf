# Security group del ALB: permite HTTP (80) y HTTPS (443) desde cualquier origen.
resource "aws_security_group" "alb" {
  name        = "${var.name}-sg"
  description = "Permite trafico HTTP/HTTPS hacia el ALB"
  vpc_id      = var.vpc_id

  ingress {
    description = "HTTP"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "HTTPS"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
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
    Name = "${var.name}-sg"
  })
}

# Application Load Balancer publico.
resource "aws_lb" "this" {
  name               = var.name
  internal           = false
  load_balancer_type = "application"
  security_groups    = [aws_security_group.alb.id]
  subnets            = var.subnet_ids

  tags = var.tags
}

# Listener 80 -> redirige todo el trafico a HTTPS (443).
resource "aws_lb_listener" "http" {
  load_balancer_arn = aws_lb.this.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type = "redirect"

    redirect {
      port        = "443"
      protocol    = "HTTPS"
      status_code = "HTTP_301"
    }
  }
}

# Listener 443: por ahora sin target groups, responde con un 503 fijo.
# El primer certificado de la lista es el certificado por defecto.
resource "aws_lb_listener" "https" {
  load_balancer_arn = aws_lb.this.arn
  port              = 443
  protocol          = "HTTPS"
  ssl_policy        = "ELBSecurityPolicy-TLS13-1-2-2021-06"
  certificate_arn   = var.certificate_arns[0]

  default_action {
    type = "fixed-response"

    fixed_response {
      content_type = "text/plain"
      message_body = "No target group configured"
      status_code  = "503"
    }
  }
}

# Certificados adicionales adjuntados al listener 443 (seleccion por SNI).
resource "aws_lb_listener_certificate" "additional" {
  for_each = toset(slice(var.certificate_arns, 1, length(var.certificate_arns)))

  listener_arn    = aws_lb_listener.https.arn
  certificate_arn = each.value
}

# Registros Route53 alias (A) apuntando al ALB.
resource "aws_route53_record" "alias" {
  for_each = toset(var.route53_records)

  zone_id = var.route53_zone_id
  name    = each.value
  type    = "A"

  alias {
    name                   = aws_lb.this.dns_name
    zone_id                = aws_lb.this.zone_id
    evaluate_target_health = false
  }
}
