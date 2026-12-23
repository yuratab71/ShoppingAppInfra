output "key_id" {
  value = aws_iam_access_key.this.id
}

output "key_secret" {
  value     = aws_iam_access_key.this.secret
  sensitive = true
}

output "alb_dns_name" {
  value = module.alb.alb_dns_name
}

output "nameservers" {
  value = aws_route53_zone.this.name_servers
}
