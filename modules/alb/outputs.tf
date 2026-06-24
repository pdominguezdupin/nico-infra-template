output "alb_arn" {
  description = "ARN del Application Load Balancer"
  value       = aws_lb.this.arn
}

output "alb_dns_name" {
  description = "DNS name publico del ALB"
  value       = aws_lb.this.dns_name
}

output "alb_zone_id" {
  description = "Zone ID del ALB (para alias de Route53)"
  value       = aws_lb.this.zone_id
}

output "https_listener_arn" {
  description = "ARN del listener HTTPS (443)"
  value       = aws_lb_listener.https.arn
}

output "security_group_id" {
  description = "ID del security group del ALB"
  value       = aws_security_group.alb.id
}

output "route53_record_fqdns" {
  description = "FQDNs de los registros Route53 creados"
  value       = [for r in aws_route53_record.alias : r.fqdn]
}
